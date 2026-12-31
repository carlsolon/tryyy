Imports MySql.Data.MySqlClient

Public Class Login
    Dim connectionString As String = "Server=localhost;Database=coffee;Uid=root;"
    Dim encryptionKey As String = "Hackme"
    Const maxAttempts As Integer = 5

    Private Function VigenereEncrypt(ByVal input As String, ByVal key As String) As String
        Dim output As String = ""
        Dim keyIndex As Integer = 0

        For i As Integer = 0 To input.Length - 1
            Dim charInput As Char = input(i)
            Dim charKey As Char = key(keyIndex Mod key.Length)

            If Char.IsLetter(charInput) Then
                Dim isUpper As Boolean = Char.IsUpper(charInput)
                Dim baseAscii As Integer = If(isUpper, Asc("A"), Asc("a"))
                Dim shift As Integer = Asc(Char.ToUpper(charKey)) - Asc("A")
                Dim encryptedChar As Char = Chr(((Asc(charInput) - baseAscii + shift) Mod 26) + baseAscii)

                output &= encryptedChar
                keyIndex += 1
            Else
                output &= charInput
            End If
        Next

        Return output
    End Function

    Private Function VigenereDecrypt(ByVal input As String, ByVal key As String) As String
        Dim output As String = ""
        Dim keyIndex As Integer = 0

        For i As Integer = 0 To input.Length - 1
            Dim charInput As Char = input(i)
            Dim charKey As Char = key(keyIndex Mod key.Length)

            If Char.IsLetter(charInput) Then
                Dim isUpper As Boolean = Char.IsUpper(charInput)
                Dim baseAscii As Integer = If(isUpper, Asc("A"), Asc("a"))
                Dim shift As Integer = Asc(Char.ToUpper(charKey)) - Asc("A")
                Dim decryptedChar As Char = Chr(((Asc(charInput) - baseAscii - shift + 26) Mod 26) + baseAscii)
                output &= decryptedChar
                keyIndex += 1
            Else
                output &= charInput
            End If
        Next

        Return output
    End Function

    Private Sub Login_Load(sender As Object, e As EventArgs) Handles MyBase.Load
        Me.StartPosition = FormStartPosition.CenterScreen
        CmbLogin.Items.Clear()
        CmbLogin.Items.Add("Please select role")
        CmbLogin.Items.Add("Admin")
        CmbLogin.Items.Add("Cashier")
        CmbLogin.DropDownStyle = ComboBoxStyle.DropDownList
        CmbLogin.SelectedIndex = 0
    End Sub

    Private Sub BtnLogin_Click(sender As Object, e As EventArgs) Handles BtnLogin.Click
        Dim username As String = TxtUserName.Text.Trim()
        Dim password As String = TxtPassword.Text.Trim()
        Dim isAuthenticated As Boolean = False
        Dim failedAttempts As Integer = 0

        If username = "" Or password = "" Then
            MessageBox.Show("Username and Password cannot be empty!", "Login Error", MessageBoxButtons.OK, MessageBoxIcon.Warning)
            Exit Sub
        End If

        Try
            Using connection As New MySqlConnection(connectionString)
                connection.Open()

                ' Check if user exists and fetch data
                Dim query As String = "SELECT Password, FailedAttempts FROM Users WHERE Username=@Username"
                Using cmd As New MySqlCommand(query, connection)
                    cmd.Parameters.AddWithValue("@Username", username)
                    Using reader As MySqlDataReader = cmd.ExecuteReader()
                        If reader.Read() Then
                            Dim storedPassword As String = reader("Password").ToString()
                            failedAttempts = Convert.ToInt32(reader("FailedAttempts"))

                            ' Check if account is locked
                            If failedAttempts >= maxAttempts Then
                                MessageBox.Show("Account is temporarily locked due to multiple failed login attempts. Contact admin.", "Account Locked", MessageBoxButtons.OK, MessageBoxIcon.Warning)
                                Exit Sub
                            End If

                            ' Decrypt and check password
                            Dim decryptedPassword As String = VigenereDecrypt(storedPassword, encryptionKey)
                            If decryptedPassword = password Then
                                isAuthenticated = True
                            End If
                        End If
                    End Using
                End Using

                ' Log attempt
                Dim attemptStatus As String = If(isAuthenticated, "Success", "Failed")
                Dim logQuery As String = "INSERT INTO LoginAttempts (Username, Status, Timestamp) VALUES (@Username, @Status, NOW())"
                Using logCmd As New MySqlCommand(logQuery, connection)
                    logCmd.Parameters.AddWithValue("@Username", username)
                    logCmd.Parameters.AddWithValue("@Status", attemptStatus)
                    logCmd.ExecuteNonQuery()
                End Using

                ' Update failed attempts count
                If Not isAuthenticated Then
                    failedAttempts += 1
                    Dim updateQuery As String = "UPDATE Users SET FailedAttempts=@FailedAttempts WHERE Username=@Username"
                    Using updateCmd As New MySqlCommand(updateQuery, connection)
                        updateCmd.Parameters.AddWithValue("@Username", username)
                        updateCmd.Parameters.AddWithValue("@FailedAttempts", failedAttempts)
                        updateCmd.ExecuteNonQuery()
                    End Using
                Else
                    ' Reset failed attempts after successful login
                    Dim resetQuery As String = "UPDATE Users SET FailedAttempts=0 WHERE Username=@Username"
                    Using resetCmd As New MySqlCommand(resetQuery, connection)
                        resetCmd.Parameters.AddWithValue("@Username", username)
                        resetCmd.ExecuteNonQuery()
                    End Using
                End If

                connection.Close()
            End Using

            If isAuthenticated Then
                MessageBox.Show("Login Successful!", "Success", MessageBoxButtons.OK, MessageBoxIcon.Information)
                Dim dashboard As New AdminDashboard()
                dashboard.Show()
                Me.Hide()
            Else
                MessageBox.Show($"Invalid Username or Password. Attempts left: {maxAttempts - failedAttempts}", "Login Failed", MessageBoxButtons.OK, MessageBoxIcon.Error)
            End If

        Catch ex As Exception
            MessageBox.Show("Database error: " & ex.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error)
        End Try
    End Sub

    Private Sub chkShowPass_CheckedChanged(sender As Object, e As EventArgs) Handles chkShowPass.CheckedChanged
        TxtPassword.PasswordChar = If(chkShowPass.Checked, CChar(""), CChar("*"))
    End Sub

    Private Sub BtnExit_Click(sender As Object, e As EventArgs) Handles BtnExit.Click
        Dim result As DialogResult = MessageBox.Show("Are you sure you want to exit?", "Confirm Exit", MessageBoxButtons.YesNo, MessageBoxIcon.Question)
        If result = DialogResult.Yes Then
            Application.Exit()
        End If
    End Sub
End Class
