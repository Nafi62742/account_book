class Accounts {
  int? id;
  int? datatype;
  String? email;
  String? date;
  int? category;
  int? amount;
  String? memo;

  Accounts({
    this.id,
    this.datatype,
    this.email,
    this.date,
    this.category,
    this.amount,
    this.memo,
  });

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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['dataType'] = datatype;
    data['email'] = email;
    data['date'] = date;
    data['Category'] = category;
    data['amount'] = amount;
    data['memo'] = memo;
    return data;
  }
}
