class User {
  final int? id;
  final String email;
  final String password;
  final String fullName;
  final String mobileNumber;
  final String? username;
  final String? gender;
  final String? dateOfBirth;

  User({
    this.id,
    required this.email,
    required this.password,
    required this.fullName,
    required this.mobileNumber,
    this.username,
    this.gender,
    this.dateOfBirth,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'password': password,
      'fullName': fullName,
      'mobileNumber': mobileNumber,
      'username': username,
      'gender': gender,
      'dateOfBirth': dateOfBirth,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      password: map['password'],
      fullName: map['fullName'],
      mobileNumber: map['mobileNumber'],
      username: map['username'],
      gender: map['gender'],
      dateOfBirth: map['dateOfBirth'],
    );
  }
}