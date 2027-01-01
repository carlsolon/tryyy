// lib/main.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

void main() => runApp(const MyApp());

const String ESP_DEVICE_NAME = "ESP32_BLE";
final Guid SERVICE_GUID = Guid("6E400001-B5A3-F393-E0A9-E50E24DCCA9E");
final Guid TX_CHAR = Guid("6E400003-B5A3-F393-E0A9-E50E24DCCA9E"); // notify (ESP -> app)
final Guid RX_CHAR = Guid("6E400002-B5A3-F393-E0A9-E50E24DCCA9E"); // write  (app -> ESP)

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ESP32 BLE Demo',
      home: const BleHomePage(),
    );
  }
}

class BleHomePage extends StatefulWidget {
  const BleHomePage({super.key});
  @override
  State<BleHomePage> createState() => _BleHomePageState();
}

class _BleHomePageState extends State<BleHomePage> {
  final FlutterBluePlus _fbp = FlutterBluePlus();
  final List<ScanResult> _scanResults = [];
  BluetoothDevice? _device;
  BluetoothCharacteristic? _txCharacteristic;
  BluetoothCharacteristic? _rxCharacteristic;
  final List<String> _log = [];
  StreamSubscription<List<ScanResult>>? _scanSub;
  StreamSubscription<List<int>>? _notifySub;
  bool _scanning = false;
  final TextEditingController _textCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ensurePermissions();
  }

  Future<void> _ensurePermissions() async {
    if (Platform.isAndroid) {
      // Request location for older devices
      await Permission.locationWhenInUse.request();
      // Request bluetooth runtime perms if permission_handler supports them (Android 12+)
      try {
        if (await Permission.bluetoothScan.isDenied) {
          await Permission.bluetoothScan.request();
        }
        if (await Permission.bluetoothConnect.isDenied) {
          await Permission.bluetoothConnect.request();
        }
      } catch (e) {
        // some versions of permission_handler do not define bluetooth perms; ignore
      }
    }
  }

  void _startScan() async {
    setState(() {
      _scanResults.clear();
      _scanning = true;
    });
    await _ensurePermissions();
    FlutterBluePlus.stopScan();
    FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));
    _scanSub = FlutterBluePlus.scanResults.listen((results) {
      setState(() {
        _scanResults.clear();
        _scanResults.addAll(results);
      });
    });
    FlutterBluePlus.isScanning.listen((scanning) {
      setState(() => _scanning = scanning);
    });
  }

  Future<void> _connect(ScanResult r) async {
    _device = r.device;
    _logAdd("Connecting to ${r.device.name} (${r.device.id})...");
    try {
      await _device!.connect(autoConnect: false).timeout(const Duration(seconds: 10));
    } catch (e) {
      // ignore if already connected
    }
    List<BluetoothService> services = await _device!.discoverServices();
    for (var s in services) {
      if (s.uuid == SERVICE_GUID) {
        for (var c in s.characteristics) {
          if (c.uuid == TX_CHAR) {
            _txCharacteristic = c;
            await c.setNotifyValue(true);
            _notifySub?.cancel();
            _notifySub = c.value.listen((data) {
              final text = utf8.decode(data);
              _logAdd("ESP32 → $text");
            });
          }
          if (c.uuid == RX_CHAR) {
            _rxCharacteristic = c;
          }
        }
      }
    }
    _logAdd("Connected and services discovered.");
    setState(() {});
  }

  Future<void> _send(String text) async {
    if (_rxCharacteristic == null) {
      _logAdd("RX characteristic not found.");
      return;
    }
    final bytes = utf8.encode(text);
    try {
      await _rxCharacteristic!.write(bytes, withoutResponse: true);
      _logAdd("You → $text");
    } catch (e) {
      _logAdd("Write failed: $e");
    }
  }

  void _logAdd(String s) {
    setState(() => _log.insert(0, "${DateTime.now().toIso8601String().split('T').last} $s"));
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    _notifySub?.cancel();
    _device?.disconnect();
    super.dispose();
  }

  Widget _buildDeviceTile(ScanResult r) {
    return ListTile(
      title: Text(r.device.name.isNotEmpty ? r.device.name : r.device.id.toString()),
      subtitle: Text(r.advertisementData.localName ?? ""),
      trailing: ElevatedButton(
        child: const Text("Connect"),
        onPressed: () => _connect(r),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ESP32 BLE Demo'),
        actions: [
          IconButton(
            icon: _scanning ? const Icon(Icons.stop) : const Icon(Icons.search),
            onPressed: _scanning ? () => FlutterBluePlus.stopScan() : _startScan,
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _scanResults.isEmpty
              ? const Center(child: Text("No devices found. Press search."))
              : ListView(
                  children: _scanResults.map(_buildDeviceTile).toList(),
                ),
          ),
          if (_device != null) Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(children: [
              Text("Connected to: ${_device!.name.isNotEmpty ? _device!.name : _device!.id}"),
              Row(
                children: [
                  Expanded(
                    child: TextField(controller: _textCtrl, decoration: const InputDecoration(hintText: "Message to ESP32")),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_textCtrl.text.isNotEmpty) {
                        _send(_textCtrl.text);
                        _textCtrl.clear();
                      }
                    },
                    child: const Text("Send"),
                  ),
                ],
              ),
            ]),
          ),
          const Divider(),
          SizedBox(height: 140, child: _log.isEmpty ? const Center(child: Text("No messages yet.")) : ListView(children: _log.map((s) => Text(s)).toList())),
        ],
      ),
    );
  }
}
