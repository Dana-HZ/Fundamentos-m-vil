class AccountData {
  String name;
  String lastName;
  String email;
  String? password;

  AccountData({
    required this.name,
    required this.lastName,
    required this.email,
    this.password,
  });

  String get fullName => '$name $lastName'.trim();
}
