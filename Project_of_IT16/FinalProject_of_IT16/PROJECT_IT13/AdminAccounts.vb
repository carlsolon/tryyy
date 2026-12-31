Imports MySql.Data.MySqlClient

Public Class AdminAccounts
    Dim connectionString As String = "Server=localhost;Database=coffee;Uid=root;"
    Dim encryptionKey As String = "Hackme" ' Change this key

    ' Declare form instances for navigation
    Private adminDashboard As AdminDashboard
    Private adminCashier As AdminCashier
    Private adminSales As AdminSales
    Private adminInventory As AdminInventory

    ' Function to open forms and prevent multiple instances
    Private Sub OpenForm(ByRef formInstance As Form, formType As Type)
        If formInstance Is Nothing OrElse formInstance.IsDisposed Then
            formInstance = CType(Activator.CreateInstance(formType), Form)
            formInstance.Show()
            Me.Hide()
        Else
            formInstance.BringToFront()
        End If
    End Sub

    ' Encrypt only letters using Vigenère Cipher
    Public Function VigenereEncrypt(ByVal input As String, ByVal key As String) As String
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

    Private Sub AdminAccounts_Load(sender As Object, e As EventArgs) Handles MyBase.Load
        Try
            Using connection As New MySqlConnection(connectionString)
                connection.Open()
                connection.Close()
            End Using
        Catch ex As Exception
            MessageBox.Show("Connection failed: " & ex.Message)
        End Try
        LoadUsers()
        cmbRole.Items.AddRange(New String() {"Admin", "Cashier"})
        cmbCategory.Items.AddRange(New String() {"Admin", "Cashier"})
    End Sub

    Private Sub LoadUsers()
        Try
            Using connection As New MySqlConnection(connectionString)
                connection.Open()

                ' Prepare search query
                Dim query As String = "SELECT * FROM Users"
                If txtSearch.Text.Trim().Length > 0 Then  ' Check if search text is present
                    query &= " WHERE Name LIKE @searchText"  ' Add WHERE clause for searching by Name
                End If

                ' Execute query with parameter (if search is used)
                Using cmd As New MySqlCommand(query, connection)
                    If txtSearch.Text.Trim().Length > 0 Then
                        cmd.Parameters.AddWithValue("@searchText", "%" & txtSearch.Text.Trim() & "%")
                    End If
                    Dim adapter As New MySqlDataAdapter(cmd)
                    Dim table As New DataTable()
                    adapter.Fill(table)
                    dgvUsers.DataSource = table
                End Using

                connection.Close()
            End Using
        Catch ex As Exception
            MessageBox.Show("Error loading data: " + ex.Message)
        End Try
    End Sub


    Private Sub btnAdd_Click(sender As Object, e As EventArgs) Handles btnAdd.Click
        If String.IsNullOrEmpty(txtName.Text) OrElse String.IsNullOrEmpty(txtPassword.Text) OrElse cmbRole.SelectedIndex = -1 Then
            MessageBox.Show("Please fill all fields to add a user.", "Missing Information", MessageBoxButtons.OK, MessageBoxIcon.Warning)
            Exit Sub
        End If

        ' Check for strong password (at least 8 characters, includes uppercase, lowercase, number, and special character)
        If Not IsStrongPassword(txtPassword.Text) Then
            MessageBox.Show("Password must be at least 8 characters long, contain an uppercase letter, a number, and a special character.", "Weak Password", MessageBoxButtons.OK, MessageBoxIcon.Warning)
            Exit Sub
        End If

        Dim encryptedPassword As String = VigenereEncrypt(txtPassword.Text, encryptionKey)
        Try
            Using connection As New MySqlConnection(connectionString)
                connection.Open()
                Dim query As String = "INSERT INTO Users (Name, Gender, ContactNo, Address, Username, Password, Role) VALUES (@Name, @Gender, @ContactNo, @Address, @Username, @Password, @Role)"
                Using cmd As New MySqlCommand(query, connection)
                    cmd.Parameters.AddWithValue("@Name", txtName.Text)
                    cmd.Parameters.AddWithValue("@Gender", txtGender.Text)
                    cmd.Parameters.AddWithValue("@ContactNo", txtContactNo.Text)
                    cmd.Parameters.AddWithValue("@Address", txtAddress.Text)
                    cmd.Parameters.AddWithValue("@Username", txtUsername.Text)
                    cmd.Parameters.AddWithValue("@Password", encryptedPassword)
                    cmd.Parameters.AddWithValue("@Role", cmbRole.Text)
                    cmd.ExecuteNonQuery()
                End Using
                MessageBox.Show("User Added Successfully!")
                LoadUsers()
                connection.Close()
            End Using
        Catch ex As Exception
            MessageBox.Show("Error adding user: " & ex.Message)
        End Try
    End Sub

    ' Function to check if the password is strong
    Private Function IsStrongPassword(password As String) As Boolean
        ' Check if password length is at least 8 characters
        ' Check if password contains at least one uppercase letter
        ' Check if password contains at least one number
        ' Check if password contains at least one special character
        Dim minLength As Integer = 8
        Dim hasUpperCase As Boolean = password.Any(Function(c) Char.IsUpper(c))
        Dim hasNumber As Boolean = password.Any(Function(c) Char.IsDigit(c))
        Dim hasSpecialChar As Boolean = password.Any(Function(c) Not Char.IsLetterOrDigit(c))

        Return password.Length >= minLength AndAlso hasUpperCase AndAlso hasNumber AndAlso hasSpecialChar
    End Function


    Private Sub btnDelete_Click(sender As Object, e As EventArgs) Handles btnDelete.Click
        If dgvUsers.SelectedRows.Count > 0 Then
            Dim Id As Integer = CInt(dgvUsers.SelectedRows(0).Cells("Id").Value)
            If MessageBox.Show("Are you sure to delete this record?", "Delete Confirmation", MessageBoxButtons.YesNo) = DialogResult.Yes Then
                Try
                    Using connection As New MySqlConnection(connectionString)
                        connection.Open()
                        Using cmd As New MySqlCommand("DELETE FROM Users WHERE Id = @Id", connection)
                            cmd.Parameters.AddWithValue("@Id", Id)
                            cmd.ExecuteNonQuery()
                        End Using
                        connection.Close()
                    End Using
                    LoadUsers()
                    MessageBox.Show("User deleted successfully.")
                Catch ex As Exception
                    MessageBox.Show("Error deleting user: " & ex.Message)
                End Try
            End If
        Else
            MessageBox.Show("Please select a user to delete")
        End If
    End Sub

    Private Sub btnUpdate_Click(sender As Object, e As EventArgs) Handles btnUpdate.Click
        If dgvUsers.SelectedRows.Count > 0 Then
            Dim Id As Integer = CInt(dgvUsers.SelectedRows(0).Cells("Id").Value)
            Dim encryptedPassword As String = VigenereEncrypt(txtPassword.Text, encryptionKey)

            Try
                Using connection As New MySqlConnection(connectionString)
                    connection.Open()
                    Using cmd As New MySqlCommand("UPDATE Users SET Name=@Name, Gender=@Gender, ContactNo=@ContactNo, Address=@Address, Username=@Username, Password=@Password, Role=@Role WHERE Id=@Id", connection)
                        cmd.Parameters.AddWithValue("@Id", Id)
                        cmd.Parameters.AddWithValue("@Name", txtName.Text)
                        cmd.Parameters.AddWithValue("@Gender", txtGender.Text)
                        cmd.Parameters.AddWithValue("@ContactNo", txtContactNo.Text)
                        cmd.Parameters.AddWithValue("@Address", txtAddress.Text)
                        cmd.Parameters.AddWithValue("@Username", txtUsername.Text)
                        cmd.Parameters.AddWithValue("@Password", encryptedPassword)
                        cmd.Parameters.AddWithValue("@Role", cmbRole.Text)
                        cmd.ExecuteNonQuery()
                    End Using
                    connection.Close()
                End Using
                LoadUsers()
                MessageBox.Show("User updated Successfully.")
            Catch ex As Exception
                MessageBox.Show("Error updating user: " & ex.Message)
            End Try
        Else
            MessageBox.Show("Please select a user to update.")
        End If
    End Sub

    Private Sub btnDashboard_Click(sender As Object, e As EventArgs) Handles btnDashboard.Click
        Dim cashier As New AdminDashboard()
        cashier.Show()
        Me.Hide()
    End Sub

    Private Sub btnCashier_Click(sender As Object, e As EventArgs) Handles btnCashier.Click
        Dim dashboard As New AdminCashier()
        dashboard.Show()
        Me.Hide()
    End Sub

    Private Sub btnSales_Click(sender As Object, e As EventArgs) Handles btnSales.Click
        Dim dashboard As New AdminSales()
        dashboard.Show()
        Me.Hide()
    End Sub

    Private Sub btnInventory_Click(sender As Object, e As EventArgs) Handles btnInventory.Click
        Dim dashboard As New AdminInventory()
        dashboard.Show()
        Me.Hide()
    End Sub

    Private Sub btnLogout_Click(sender As Object, e As EventArgs) Handles BtnLogout.Click
        ' Show a confirmation dialog
        Dim result As DialogResult = MessageBox.Show("Are you sure you want to log out?", "Confirm Logout", MessageBoxButtons.YesNo, MessageBoxIcon.Question)

        ' If the user clicks "Yes", proceed with the logout process
        If result = DialogResult.Yes Then
            Dim dashboard As New Login()
            dashboard.Show()
            Me.Hide() ' Hide the current form
        End If
    End Sub

    Private Sub btnClear_Click(sender As Object, e As EventArgs) Handles btnClear.Click
        txtName.Text = ""
        txtGender.Text = ""
        txtContactNo.Text = ""
        txtAddress.Text = ""
        txtUsername.Text = ""
        txtPassword.Text = ""
        cmbRole.SelectedIndex = -1
    End Sub
End Class
