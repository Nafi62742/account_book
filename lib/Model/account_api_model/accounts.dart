
// String apiUrl2= "https://mocki.io/v1/6341630c-44ca-4e19-ab80-848d64df0a14#";

class Accounts {
  int? id;
  int? datatype;
  String? email;
  String? date;
  int? category;
  int? amount;
  String? memo;

  Accounts({this.id, this.datatype, this.email, this.date, this.category, this.amount, this.memo});

  Accounts.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    datatype = json['dataType'];
    email = json['email'];
    date = json['date'];
    category = json['Category'];
    amount = json['amount'];
    memo = json['memo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['dataType'] = this.datatype;
    data['email'] = this.email;
    data['date'] = this.date;
    data['Category'] = this.category;
    data['amount'] = this.amount;
    data['memo'] = this.memo;
    return data;
  }
}

/*

class Accounts {
  int? id;
  String? date;
  int? category;
  int? amount;
  String? memo;

  Accounts({this.id, this.date, this.category, this.amount, this.memo});

  Accounts.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    date = json['date'];
    category = json['Category'];
    amount = json['amount'];
    memo = json['memo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['date'] = this.date;
    data['Category'] = this.category;
    data['amount'] = this.amount;
    data['memo'] = this.memo;
    return data;
  }
}

*/
