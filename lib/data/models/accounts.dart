class Accounts {
  int? id;
  int? datatype;
  String? email;
  String? date;
  int? category;
  int? amount;
  String? memo;

  // --- Google Sheet sync -----------------------------------------------------

  /// Permanent ID shared with the Google Sheet (a UUID). The local [id] is a
  /// device-only number and can't identify a row across devices.
  String? syncId;

  /// When this entry last changed in the app (UTC ISO-8601, milliseconds).
  String? updatedAt;

  /// Deleted in the app but not yet removed from the sheet. Hidden everywhere
  /// in the app; dropped for good after the next sync.
  bool deleted;

  /// Changed in the app since the last sync.
  bool dirty;

  /// Content fingerprint of this entry as of the last sync, used to spot edits
  /// made in the sheet. Null if the entry has never been synced.
  String? syncedHash;

  Accounts({
    this.id,
    this.datatype,
    this.email,
    this.date,
    this.category,
    this.amount,
    this.memo,
    this.syncId,
    this.updatedAt,
    this.deleted = false,
    this.dirty = false,
    this.syncedHash,
  });

  Accounts copy() => Accounts(
    id: id,
    datatype: datatype,
    email: email,
    date: date,
    category: category,
    amount: amount,
    memo: memo,
    syncId: syncId,
    updatedAt: updatedAt,
    deleted: deleted,
    dirty: dirty,
    syncedHash: syncedHash,
  );

  Accounts.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      datatype = json['dataType'],
      email = json['email'],
      date = json['date'],
      category = json['Category'],
      amount = json['amount'],
      memo = json['memo'],
      syncId = json['syncId'],
      updatedAt = json['updatedAt'],
      deleted = json['deleted'] == true,
      dirty = json['dirty'] == true,
      syncedHash = json['syncedHash'];

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['dataType'] = datatype;
    data['email'] = email;
    data['date'] = date;
    data['Category'] = category;
    data['amount'] = amount;
    data['memo'] = memo;
    data['syncId'] = syncId;
    data['updatedAt'] = updatedAt;
    data['deleted'] = deleted;
    data['dirty'] = dirty;
    data['syncedHash'] = syncedHash;
    return data;
  }
}
