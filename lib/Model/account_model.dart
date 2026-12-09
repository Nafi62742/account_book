import 'package:cloud_firestore/cloud_firestore.dart';


class AccountModel{
  final String? id;
  final String? fullName;
  final String? email;
  final String? dob;
  // final String? cat;


  AccountModel({
    this.id,
    this.fullName,
    this.email,
    this.dob,
    // this.cat
  });
  toJS(){
    return {
      "name": fullName,
      "email": email,
      "dob":  dob,
      // "category": cat
    };
  }
  factory AccountModel.fromSnapshot(DocumentSnapshot <Map<String, dynamic>> document){
    final data = document.data();
    return AccountModel(
      id : document.id,
      fullName: data?['name'],
      email: data?["email"],
      dob: data?['dob'],
      // cat: data?['cat']

    );
  }

}