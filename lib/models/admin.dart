// lib/models/admin.dart
class Admin {
  final String username;
  final String password;
  final String email;
  final String phone;
  final String fullName;
  final String birthDate;

  const Admin({
    required this.username,
    required this.password,
    required this.email,
    required this.phone,
    required this.fullName,
    required this.birthDate,
  });
}

// Единственный админ
const admin = Admin(
  username: 'aruadmin',
  password: '02092007@Ru',
  email: 'aruzhan@gmail.com',
  phone: '+7 776 128 1992',
  fullName: 'Аружан Шакенова',
  birthDate: '02.09.2007',
);
