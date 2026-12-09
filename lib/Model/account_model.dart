class AccountModel {
  final String? id;
  final String? fullName;
  final String? email;
  final String? dob;

  AccountModel({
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

  factory AccountModel.fromJson(Map<String, dynamic> data) {
    return AccountModel(
      id: data['id']?.toString(),
      fullName: data['name']?.toString(),
      email: data['email']?.toString(),
      dob: data['dob']?.toString(),
    );
  }
}
