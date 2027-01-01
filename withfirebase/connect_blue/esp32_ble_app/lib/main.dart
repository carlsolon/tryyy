// import 'package:esp32_ble_app/ble.dart';
// import 'package:esp32_ble_app/ble_man.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:audioplayers/audioplayers.dart';
// import 'package:esp32_ble_app/SetTimerScreen.dart';
// import 'package:esp32_ble_app/sound.dart';
// import 'package:esp32_ble_app/data.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'ComfortNap',
//       theme: ThemeData(
//         textTheme: GoogleFonts.poppinsTextTheme(
//           Theme.of(context).textTheme,
//         ),
//       ),
//       home: const ComfortNapScreen(),
//     );
//   }
// }

// class ComfortNapScreen extends StatefulWidget {
//   const ComfortNapScreen({super.key});
//   @override
//   State<ComfortNapScreen> createState() => _ComfortNapScreenState();
// }

// class _ComfortNapScreenState extends State<ComfortNapScreen> {
//   double vibrationLevel = 0.6;
//   double heatLevel = 38.0;
//   double musicVolume = 0.6;
//   bool bleConnected = false;

//   // AudioPlayer for sounds
//   final AudioPlayer _audioPlayer = AudioPlayer();
//   String? selectedSoundLabel; // Initially no sound selected
//   String? selectedSoundFile;

//   @override
//   void initState() {
//     super.initState();
//     // Listen to BLE connection changes
//     BLEManager.instance.connectionStream.listen((isConnected) {
//       if (mounted) {
//         setState(() {
//           bleConnected = isConnected;
//         });
//       }
//     });
//   }

//   // Play the currently selected sound
//   Future<void> _playSelectedSound() async {
//     try {
//       await _audioPlayer.stop();
//       if (selectedSoundFile != null) {
//         await _audioPlayer.play(AssetSource('sounds/$selectedSoundFile'));
//         await _audioPlayer.setVolume(musicVolume);
//       }
//     } catch (e) {
//       print("⚠️ Error playing sound: $e");
//     }
//   }

//   @override
//   void dispose() {
//     _audioPlayer.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF0D0B2E),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(18.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     "ComfortNap",
//                     style: GoogleFonts.poppins(
//                       fontSize: 28,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.history_rounded,
//                         color: Colors.cyanAccent, size: 28),
//                     tooltip: "Sleep Record History",
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                             builder: (context) => const SleepSessionScreen()),
//                       );
//                     },
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 25),

//               // Vibration Slider
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF1E1B48),
//                   borderRadius: BorderRadius.circular(15),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text("Vibration Level",
//                         style: GoogleFonts.poppins(
//                             color: Colors.white, fontSize: 18)),
//                     const SizedBox(height: 8),
//                     Row(
//                       children: [
//                         const Icon(Icons.vibration, color: Colors.blue),
//                         Expanded(
//                           child: Slider(
//                             value: vibrationLevel,
//                             min: 0,
//                             max: 1,
//                             activeColor: Colors.blue,
//                             inactiveColor: Colors.blue.withOpacity(0.4),
//                             onChanged: (val) {
//                               setState(() => vibrationLevel = val);
//                             },
//                             onChangeEnd: (val) async {
//                               if (BLEManager.instance.connected) {
//                                 int levelPercent = (val * 100).round();
//                                 await BLEManager.instance
//                                     .send("VIB:$levelPercent");
//                                 print("✅ Final VIB:$levelPercent sent to ESP32");
//                               }
//                             },
//                           ),
//                         ),
//                         Text("${(vibrationLevel * 100).round()}%",
//                             style: GoogleFonts.poppins(color: Colors.white)),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 16),

//               // Heat Level Slider
//               _buildSliderTile(
//                 title: "Heat Level",
//                 icon: Icons.thermostat,
//                 color: Colors.orange,
//                 value: heatLevel,
//                 min: 20,
//                 max: 50,
//                 label: "${heatLevel.round()}°C",
//                 onChanged: (val) => setState(() => heatLevel = val),
//               ),

//               const SizedBox(height: 16),

//               // 🎵 Enhanced Music Sounds UI
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(20),
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFF1E1B48), Color(0xFF2A2760)],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.4),
//                       offset: const Offset(0, 4),
//                       blurRadius: 8,
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text("Music Sounds",
//                         style: GoogleFonts.poppins(
//                             color: Colors.white,
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold)),
//                     const SizedBox(height: 12),
//                     Row(
//                       children: [
//                         // Sound Icon
//                         Container(
//                           decoration: BoxDecoration(
//                             color: Colors.purpleAccent,
//                             shape: BoxShape.circle,
//                           ),
//                           padding: const EdgeInsets.all(12),
//                           child: const Icon(Icons.music_note,
//                               color: Colors.white, size: 28),
//                         ),
//                         const SizedBox(width: 12),

//                         // Sound Label & Playing Indicator
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(selectedSoundLabel ?? "None",
//                                 style: GoogleFonts.poppins(
//                                     color: Colors.white,
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w500)),
//                             if (_audioPlayer.state == PlayerState.playing)
//                               Row(
//                                 children: const [
//                                   Icon(Icons.equalizer,
//                                       color: Colors.cyanAccent, size: 16),
//                                   SizedBox(width: 4),
//                                   Text("Playing",
//                                       style: TextStyle(
//                                           color: Colors.cyanAccent,
//                                           fontSize: 12)),
//                                 ],
//                               ),
//                           ],
//                         ),
//                         const Spacer(),

//                         // Play/Pause Button
//                         CircleAvatar(
//                           backgroundColor: Colors.purple,
//                           radius: 20,
//                           child: IconButton(
//                             icon: Icon(
//                               _audioPlayer.state == PlayerState.playing
//                                   ? Icons.pause
//                                   : Icons.play_arrow,
//                               color: Colors.white,
//                             ),
//                             onPressed: () async {
//                               if (selectedSoundFile == null) return;

//                               if (_audioPlayer.state == PlayerState.playing) {
//                                 await _audioPlayer.pause();
//                               } else if (_audioPlayer.state ==
//                                   PlayerState.paused) {
//                                 await _audioPlayer.resume();
//                               } else {
//                                 await _playSelectedSound();
//                               }
//                               setState(() {});
//                             },
//                           ),
//                         ),

//                         const SizedBox(width: 8),

//                         // Stop Button
//                         CircleAvatar(
//                           backgroundColor: Colors.redAccent,
//                           radius: 20,
//                           child: IconButton(
//                             icon: const Icon(Icons.stop, color: Colors.white),
//                             onPressed: () async {
//                               await _audioPlayer.stop();
//                               setState(() {});
//                             },
//                           ),
//                         ),
//                       ],
//                     ),

//                     const SizedBox(height: 12),

//                     // Volume Slider
//                     SliderTheme(
//                       data: SliderTheme.of(context).copyWith(
//                         activeTrackColor: Colors.purpleAccent,
//                         inactiveTrackColor: Colors.white24,
//                         thumbColor: Colors.purple,
//                         overlayColor: Colors.purple.withOpacity(0.2),
//                       ),
//                       child: Slider(
//                         value: musicVolume,
//                         min: 0,
//                         max: 1,
//                         onChanged: (val) async {
//                           setState(() => musicVolume = val);
//                           await _audioPlayer.setVolume(val);
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 16),

//               // Timer
//               GestureDetector(
//                 onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                         builder: (context) => const SetTimerScreen())),
//                 child: Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF1E1B48),
//                     borderRadius: BorderRadius.circular(15),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.hourglass_bottom, color: Colors.yellow),
//                       const SizedBox(width: 8),
//                       Text("Set Timer",
//                           style: GoogleFonts.poppins(
//                               color: Colors.white, fontSize: 16)),
//                       const Spacer(),
//                       const Icon(Icons.arrow_forward_ios,
//                           color: Colors.yellow),
//                     ],
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 20),

//               // Start Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blueAccent,
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                   ),
//                   onPressed: () async {
//                     if (BLEManager.instance.connected) {
//                       await BLEManager.instance.send("ON");
//                       print("Sent ON to ESP32 (motor ON)");
//                     } else {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                             content: Text("Please connect to ESP32 first")),
//                       );
//                     }
//                   },
//                   child: Text("Start Session",
//                       style: GoogleFonts.poppins(
//                           fontSize: 18, fontWeight: FontWeight.w500)),
//                 ),
//               ),

//               const SizedBox(height: 12),

//               // Stop Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.redAccent,
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                   ),
//                   onPressed: () async {
//                     if (BLEManager.instance.connected) {
//                       await BLEManager.instance.send("OFF");
//                       print("Sent OFF to ESP32 (motor OFF)");
//                     } else {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                             content: Text("Please connect to ESP32 first")),
//                       );
//                     }
//                   },
//                   child: Text("Stop Session",
//                       style: GoogleFonts.poppins(
//                           fontSize: 18, fontWeight: FontWeight.w500)),
//                 ),
//               ),

//               const SizedBox(height: 12),

//               // Sleep Sounds Button
//               GestureDetector(
//                 onTap: () async {
//                   final result = await Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => const SoundScreen()),
//                   );

//                   if (result != null && mounted) {
//                     setState(() {
//                       selectedSoundLabel = result['label'];
//                       selectedSoundFile = result['file'];
//                     });

//                     // Play sound after selection
//                     _playSelectedSound();
//                   }
//                 },
//                 child: Container(
//                   padding: const EdgeInsets.all(14),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF1E1B48),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Row(
//                     children: [
//                       Text("Sleep Sounds",
//                           style: GoogleFonts.poppins(
//                               color: Colors.white, fontSize: 16)),
//                       const Spacer(),
//                       Text(
//                         selectedSoundLabel ?? "",
//                         style: GoogleFonts.poppins(
//                           color: Colors.cyanAccent,
//                           fontSize: 16,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       const Icon(Icons.arrow_forward_ios, color: Colors.white),
//                     ],
//                   ),
//                 ),
//               ),

//               const Spacer(),

//               // BLE Connect / Disconnect
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton.icon(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor:
//                         bleConnected ? Colors.redAccent : Colors.green.shade600,
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20)),
//                   ),
//                   icon: const Icon(Icons.bluetooth, color: Colors.white),
//                   label: Text(
//                     bleConnected ? "Disconnect" : "Connect",
//                     style: GoogleFonts.poppins(
//                         color: Colors.white,
//                         fontSize: 18,
//                         fontWeight: FontWeight.w500),
//                   ),
//                   onPressed: () async {
//                     if (bleConnected) {
//                       await BLEManager.instance.disconnect();
//                       print("Manually disconnected from ESP32");
//                     } else {
//                       final result = await Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => const BleHomePage()),
//                       );
//                       if (result != null) {
//                         await BLEManager.instance.connect(result);
//                         print("Connected and ready to send commands");
//                       }
//                     }
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSliderTile({
//     required String title,
//     required IconData icon,
//     required Color color,
//     required double value,
//     required double min,
//     required double max,
//     required String label,
//     required Function(double) onChanged,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: const Color(0xFF1E1B48),
//         borderRadius: BorderRadius.circular(15),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title,
//               style: GoogleFonts.poppins(color: Colors.white, fontSize: 18)),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Icon(icon, color: color),
//               Expanded(
//                 child: Slider(
//                   value: value,
//                   min: min,
//                   max: max,
//                   activeColor: color,
//                   inactiveColor: color.withOpacity(0.4),
//                   onChanged: onChanged,
//                 ),
//               ),
//               Text(label, style: GoogleFonts.poppins(color: Colors.white)),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:async';

import 'package:esp32_ble_app/ble.dart';
import 'package:esp32_ble_app/ble_man.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:esp32_ble_app/SetTimerScreen.dart';
import 'package:esp32_ble_app/sound.dart';
import 'package:esp32_ble_app/data.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // from flutterfire configure

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ComfortNap',
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      home: const ComfortNapScreen(),
    );
  }
}

class ComfortNapScreen extends StatefulWidget {
  const ComfortNapScreen({super.key});
  @override
  State<ComfortNapScreen> createState() => _ComfortNapScreenState();
}

class _ComfortNapScreenState extends State<ComfortNapScreen> {
  double vibrationLevel = 0.6;
  double heatLevel = 38.0;
  double musicVolume = 0.6;
  bool bleConnected = false;

  // AudioPlayer for sounds
  final AudioPlayer _audioPlayer = AudioPlayer();
  PlayerState _playerState = PlayerState.stopped;
  late final StreamSubscription<PlayerState> _playerStateSub;

  String? selectedSoundLabel; // Initially no sound selected
  String? selectedSoundFile;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();

    // Listen to BLE connection changes
    BLEManager.instance.connectionStream.listen((isConnected) {
      if (mounted) setState(() => bleConnected = isConnected);
    });

    // Listen to audio player state
    _playerStateSub = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _playerState = state);
    });
  }

  @override
  void dispose() {
    _playerStateSub.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playSelectedSound() async {
    try {
      await _audioPlayer.stop();
      if (selectedSoundFile != null) {
        await _audioPlayer.play(AssetSource('sounds/$selectedSoundFile'));
        await _audioPlayer.setVolume(musicVolume);
      }
    } catch (e) {
      print("⚠️ Error playing sound: $e");
    }
  }

  // Firebase: Save session start
  Future<void> _saveSessionStart() async {
    try {
      await _firestore.collection('sleep_sessions').add({
        'start_time': DateTime.now(),
        'vibration': vibrationLevel,
        'heat': heatLevel,
        'music': selectedSoundLabel ?? "None",
        'music_volume': musicVolume,
        'status': 'started',
      });
      print("✅ Sleep session started saved to Firebase");
    } catch (e) {
      print("⚠️ Firebase error: $e");
    }
  }

  // Firebase: Save session stop
  Future<void> _saveSessionEnd() async {
    try {
      await _firestore.collection('sleep_sessions').add({
        'end_time': DateTime.now(),
        'vibration': vibrationLevel,
        'heat': heatLevel,
        'music': selectedSoundLabel ?? "None",
        'music_volume': musicVolume,
        'status': 'stopped',
      });
      print("✅ Sleep session ended saved to Firebase");
    } catch (e) {
      print("⚠️ Firebase error: $e");
    }
  }

  // Firebase: Save preferences
  Future<void> _savePreferences() async {
    try {
      await _firestore.collection('user_settings').doc('default').set({
        'vibration': vibrationLevel,
        'heat': heatLevel,
        'music': selectedSoundLabel ?? "None",
        'music_volume': musicVolume,
      });
    } catch (e) {
      print("⚠️ Error saving preferences: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0B2E),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "ComfortNap",
                    style: GoogleFonts.poppins(
                        fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  IconButton(
                    icon: const Icon(Icons.history_rounded,
                        color: Colors.cyanAccent, size: 28),
                    tooltip: "Sleep Record History",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const SleepSessionScreen()),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // Vibration Slider
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1B48),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Vibration Level",
                        style: GoogleFonts.poppins(color: Colors.white, fontSize: 18)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.vibration, color: Colors.blue),
                        Expanded(
                          child: Slider(
                            value: vibrationLevel,
                            min: 0,
                            max: 1,
                            activeColor: Colors.blue,
                            inactiveColor: Colors.blue.withOpacity(0.4),
                            onChanged: (val) {
                              setState(() => vibrationLevel = val);
                              _savePreferences();
                            },
                            onChangeEnd: (val) async {
                              if (BLEManager.instance.connected) {
                                int levelPercent = (val * 100).round().clamp(0, 100);
                                await BLEManager.instance.send("VIB:$levelPercent");
                              }
                            },
                          ),
                        ),
                        Text("${(vibrationLevel * 100).round()}%",
                            style: GoogleFonts.poppins(color: Colors.white)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Heat Level Slider
              _buildSliderTile(
                title: "Heat Level",
                icon: Icons.thermostat,
                color: Colors.orange,
                value: heatLevel,
                min: 20,
                max: 50,
                label: "${heatLevel.round()}°C",
                onChanged: (val) {
                  setState(() => heatLevel = val);
                  _savePreferences();
                },
              ),

              const SizedBox(height: 16),

              // Music UI
              _buildMusicUI(),

              const SizedBox(height: 16),

              // Timer
              GestureDetector(
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (context) => const SetTimerScreen())),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1B48),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.hourglass_bottom, color: Colors.yellow),
                      const SizedBox(width: 8),
                      Text("Set Timer",
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 16)),
                      const Spacer(),
                      const Icon(Icons.arrow_forward_ios, color: Colors.yellow),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Start Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () async {
                    if (BLEManager.instance.connected) {
                      await BLEManager.instance.send("ON");
                      await _saveSessionStart();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Please connect to ESP32 first")));
                    }
                  },
                  child: Text("Start Session",
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500)),
                ),
              ),

              const SizedBox(height: 12),

              // Stop Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () async {
                    if (BLEManager.instance.connected) {
                      await BLEManager.instance.send("OFF");
                      await _saveSessionEnd();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Please connect to ESP32 first")));
                    }
                  },
                  child: Text("Stop Session",
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500)),
                ),
              ),

              const Spacer(),

              // BLE Connect / Disconnect
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        bleConnected ? Colors.redAccent : Colors.green.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  icon: const Icon(Icons.bluetooth, color: Colors.white),
                  label: Text(
                    bleConnected ? "Disconnect" : "Connect",
                    style: GoogleFonts.poppins(
                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                  onPressed: () async {
                    if (bleConnected) {
                      await BLEManager.instance.disconnect();
                    } else {
                      final result = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const BleHomePage()));
                      if (result != null) await BLEManager.instance.connect(result);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMusicUI() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1B48), Color(0xFF2A2760)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), offset: const Offset(0, 4), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Music Sounds",
              style: GoogleFonts.poppins(
                  color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(color: Colors.purpleAccent, shape: BoxShape.circle),
                padding: const EdgeInsets.all(12),
                child: const Icon(Icons.music_note, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(selectedSoundLabel ?? "None",
                      style: GoogleFonts.poppins(
                          color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
                  if (_playerState == PlayerState.playing)
                    Row(
                      children: const [
                        Icon(Icons.equalizer, color: Colors.cyanAccent, size: 16),
                        SizedBox(width: 4),
                        Text("Playing", style: TextStyle(color: Colors.cyanAccent, fontSize: 12)),
                      ],
                    ),
                ],
              ),
              const Spacer(),
              CircleAvatar(
                backgroundColor: Colors.purple,
                radius: 20,
                child: IconButton(
                  icon: Icon(_playerState == PlayerState.playing ? Icons.pause : Icons.play_arrow,
                      color: Colors.white),
                  onPressed: () async {
                    if (selectedSoundFile == null) return;
                    if (_playerState == PlayerState.playing) {
                      await _audioPlayer.pause();
                    } else if (_playerState == PlayerState.paused) {
                      await _audioPlayer.resume();
                    } else {
                      await _playSelectedSound();
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: Colors.redAccent,
                radius: 20,
                child: IconButton(
                  icon: const Icon(Icons.stop, color: Colors.white),
                  onPressed: () async => await _audioPlayer.stop(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.purpleAccent,
              inactiveTrackColor: Colors.white24,
              thumbColor: Colors.purple,
              overlayColor: Colors.purple.withOpacity(0.2),
            ),
            child: Slider(
              value: musicVolume,
              min: 0,
              max: 1,
              onChanged: (val) async {
                setState(() => musicVolume = val);
                _savePreferences();
                await _audioPlayer.setVolume(val);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderTile({
    required String title,
    required IconData icon,
    required Color color,
    required double value,
    required double min,
    required double max,
    required String label,
    required Function(double) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B48),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.poppins(color: Colors.white, fontSize: 18)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(icon, color: color),
              Expanded(
                child: Slider(
                  value: value,
                  min: min,
                  max: max,
                  activeColor: color,
                  inactiveColor: color.withOpacity(0.4),
                  onChanged: onChanged,
                ),
              ),
              Text(label, style: GoogleFonts.poppins(color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }
}
