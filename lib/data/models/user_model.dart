class UserModel {
  final String? id;
  final String? fullName;
  final String? email;
  final String? dob;

  UserModel({
    this.id,
    this.fullName,
    this.email,
    this.dob,
  });

  Map<String, dynamic> toJS() {
    return {
      'id': id,
      'name': fullName,
      'email': email,
      'dob': dob,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> data) {
    return UserModel(
      id: data['id']?.toString(),
      fullName: data['name']?.toString(),
      email: data['email']?.toString(),
      dob: data['dob']?.toString(),
    );
  }
}
