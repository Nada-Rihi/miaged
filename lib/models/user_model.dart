class UserModel {
  final String login;
  final String password;
  final String birthday;
  final String address;
  final String postalCode;
  final String city;

  UserModel({
    required this.login,
    required this.password,
    required this.birthday,
    required this.address,
    required this.postalCode,
    required this.city,
  });

  factory UserModel.fromMap(String login, Map<String, dynamic> data) {
    return UserModel(
      login: login,
      password: data['password'] ?? '',
      birthday: data['birthday'] ?? '',
      address: data['address'] ?? '',
      postalCode: data['postalCode'] ?? '',
      city: data['city'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'password': password,
      'birthday': birthday,
      'address': address,
      'postalCode': postalCode,
      'city': city,
    };
  }
}