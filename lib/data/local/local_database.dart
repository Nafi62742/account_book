import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vault_quest/Model/account_api_model/accounts.dart';
import 'package:vault_quest/Model/user_model.dart';

class LocalUser {
  final String id;
  final String fullName;
  final String email;
  final String dob;
  final String password;

  const LocalUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.dob,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': fullName,
        'email': email,
        'dob': dob,
        'password': password,
      };

  factory LocalUser.fromJson(Map<String, dynamic> json) => LocalUser(
        id: json['id']?.toString() ?? '',
        fullName: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        dob: json['dob']?.toString() ?? '',
        password: json['password']?.toString() ?? '',
      );

  UserModel toUserModel() => UserModel(
        id: id,
        fullName: fullName,
        email: email,
        dob: dob,
      );
}

class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();

  static const _usersKey = 'vq_users';
  static const _currentUserEmailKey = 'vq_current_user_email';
  static const _transactionsKey = 'vq_transactions';
  static const _seededKey = 'vq_seeded_v1';
  static const _dailyBudgetKey = 'vq_daily_budget';
  static const _currencySymbolKey = 'vq_currency_symbol';
  static const _claimedQuestsKey = 'vq_claimed_quests';
  static const _darkModeKey = 'vq_dark_mode';

  static const String defaultDemoEmail = 'player@vaultquest.local';

  final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);

  SharedPreferences? _prefs;
  final List<LocalUser> _users = [];
  final List<Accounts> _transactions = [];
  String? _currentUserEmail;
  double _dailyBudget = 3000;
  String _currencySymbol = '¥';
  final Set<String> _claimedQuests = {};
  bool _darkMode = false;
  bool _initialized = false;

  void _notifyChanged() {
    dataVersion.value++;
  }

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();

    final seeded = _prefs?.getBool(_seededKey) ?? false;
    if (!seeded) {
      _seedDefaults();
      await _persistAll();
      await _prefs?.setBool(_seededKey, true);
    } else {
      _loadFromPrefs();
    }
    _initialized = true;
  }

  void _seedDefaults() {
    _users
      ..clear()
      ..add(const LocalUser(
        id: 'local-user-1',
        fullName: 'Vault Explorer',
        email: defaultDemoEmail,
        dob: '01-01-2000',
        password: 'password',
      ));

    _currentUserEmail = defaultDemoEmail;

    final now = DateTime.now();
    final prevMonth = DateTime(now.year, now.month - 1, 15);
    String fmt(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    _transactions
      ..clear()
      ..addAll([
        Accounts(
          id: 1,
          datatype: 0, // Income
          email: defaultDemoEmail,
          date: fmt(DateTime(now.year, now.month, 1)),
          category: 0,
          amount: 50000,
          memo: 'Monthly allowance',
        ),
        Accounts(
          id: 2,
          datatype: 1, // Spending
          email: defaultDemoEmail,
          date: fmt(DateTime(now.year, now.month, now.day)),
          category: 0, // Food
          amount: 1200,
          memo: 'Lunch & coffee',
        ),
        Accounts(
          id: 3,
          datatype: 1, // Spending
          email: defaultDemoEmail,
          date: fmt(DateTime(now.year, now.month, now.day)),
          category: 1, // Transport
          amount: 600,
          memo: 'Train pass',
        ),
        Accounts(
          id: 4,
          datatype: 2, // Assets
          email: defaultDemoEmail,
          date: fmt(DateTime(now.year, now.month, now.day)),
          category: 4, // Travel expenses / Savings
          amount: 10000,
          memo: 'Vault savings deposit',
        ),
        Accounts(
          id: 5,
          datatype: 0, // Income
          email: defaultDemoEmail,
          date: fmt(prevMonth),
          category: 0,
          amount: 45000,
          memo: 'Previous month income',
        ),
        Accounts(
          id: 6,
          datatype: 1, // Spending
          email: defaultDemoEmail,
          date: fmt(prevMonth),
          category: 3, // Movie
          amount: 1800,
          memo: 'Weekend movie',
        ),
      ]);
  }

  void _loadFromPrefs() {
    _users.clear();
    final usersRaw = _prefs?.getString(_usersKey);
    if (usersRaw != null) {
      final decoded = json.decode(usersRaw) as List<dynamic>;
      _users.addAll(
        decoded.map((e) => LocalUser.fromJson(e as Map<String, dynamic>)),
      );
    }

    _transactions.clear();
    final txRaw = _prefs?.getString(_transactionsKey);
    if (txRaw != null) {
      final decoded = json.decode(txRaw) as List<dynamic>;
      _transactions.addAll(
        decoded.map((e) => Accounts.fromJson(e as Map<String, dynamic>)),
      );
    }

    _currentUserEmail = _prefs?.getString(_currentUserEmailKey);
    _dailyBudget = _prefs?.getDouble(_dailyBudgetKey) ?? 3000;
    _currencySymbol = _prefs?.getString(_currencySymbolKey) ?? '¥';
    _darkMode = _prefs?.getBool(_darkModeKey) ?? false;
    _claimedQuests
      ..clear()
      ..addAll(_prefs?.getStringList(_claimedQuestsKey) ?? const []);
  }

  Future<void> _persistAll() async {
    await _prefs?.setString(
      _usersKey,
      json.encode(_users.map((u) => u.toJson()).toList()),
    );
    await _prefs?.setString(
      _transactionsKey,
      json.encode(_transactions.map((t) => t.toJson()).toList()),
    );
    if (_currentUserEmail != null) {
      await _prefs?.setString(_currentUserEmailKey, _currentUserEmail!);
    } else {
      await _prefs?.remove(_currentUserEmailKey);
    }
    await _prefs?.setDouble(_dailyBudgetKey, _dailyBudget);
    await _prefs?.setString(_currencySymbolKey, _currencySymbol);
    await _prefs?.setBool(_darkModeKey, _darkMode);
    await _prefs?.setStringList(_claimedQuestsKey, _claimedQuests.toList());
    _notifyChanged();
  }

  // --- Game & Preference Settings ---

  double get dailyBudget => _dailyBudget;
  String get currencySymbol => _currencySymbol;
  bool get isDarkMode => _darkMode;
  Set<String> get claimedQuests => Set<String>.unmodifiable(_claimedQuests);

  Future<void> setDailyBudget(double value) async {
    await init();
    if (value <= 0) return;
    _dailyBudget = value;
    await _persistAll();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    await init();
    if (symbol.trim().isEmpty) return;
    _currencySymbol = symbol.trim();
    await _persistAll();
  }

  Future<void> setDarkMode(bool enabled) async {
    await init();
    _darkMode = enabled;
    await _persistAll();
  }

  Future<bool> claimQuest(String questKey) async {
    await init();
    if (_claimedQuests.contains(questKey)) return false;
    _claimedQuests.add(questKey);
    await _persistAll();
    return true;
  }

  // --- Auth & Users ---

  LocalUser? get currentUser {
    if (_currentUserEmail == null) return null;
    for (final user in _users) {
      if (user.email.toLowerCase() == _currentUserEmail!.toLowerCase()) {
        return user;
      }
    }
    return null;
  }

  Future<LocalUser> signIn(String email, String password) async {
    await init();
    final normalized = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email.toLowerCase() == normalized) {
        if (user.password != password) {
          throw Exception('Incorrect password');
        }
        _currentUserEmail = user.email;
        await _persistAll();
        return user;
      }
    }
    throw Exception('No local account found for $email');
  }

  Future<LocalUser> register({
    required String email,
    required String password,
    String fullName = 'Vault Explorer',
    String dob = '',
  }) async {
    await init();
    final normalized = email.trim().toLowerCase();
    final exists = _users.any((u) => u.email.toLowerCase() == normalized);
    if (exists) {
      throw Exception('An account with this email already exists');
    }
    final user = LocalUser(
      id: 'local-user-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim().isEmpty ? 'Vault Explorer' : fullName.trim(),
      email: email.trim(),
      dob: dob.trim(),
      password: password,
    );
    _users.add(user);
    _currentUserEmail = user.email;
    await _persistAll();
    return user;
  }

  Future<void> signOut() async {
    await init();
    _currentUserEmail = null;
    await _persistAll();
  }

  Future<UserModel?> getUserByEmail(String email) async {
    await init();
    for (final user in _users) {
      if (user.email.toLowerCase() == email.trim().toLowerCase()) {
        return user.toUserModel();
      }
    }
    return null;
  }

  Future<List<UserModel>> getAllUsers() async {
    await init();
    return _users.map((u) => u.toUserModel()).toList();
  }

  Future<void> upsertUser(UserModel model) async {
    await init();
    final idx = _users.indexWhere(
      (u) =>
          (model.id != null && u.id == model.id) ||
          (model.email != null &&
              u.email.toLowerCase() == model.email!.toLowerCase()),
    );
    if (idx != -1) {
      final existing = _users[idx];
      final updatedEmail = model.email?.trim().isNotEmpty == true
          ? model.email!.trim()
          : existing.email;
      _users[idx] = LocalUser(
        id: existing.id,
        fullName: model.fullName?.trim().isNotEmpty == true
            ? model.fullName!.trim()
            : existing.fullName,
        email: updatedEmail,
        dob: model.dob?.trim() ?? existing.dob,
        password: existing.password,
      );
      if (_currentUserEmail?.toLowerCase() == existing.email.toLowerCase()) {
        _currentUserEmail = updatedEmail;
      }
    } else if (model.email != null) {
      _users.add(LocalUser(
        id: model.id ?? 'local-user-${DateTime.now().millisecondsSinceEpoch}',
        fullName: model.fullName ?? 'Vault Explorer',
        email: model.email!,
        dob: model.dob ?? '',
        password: 'password',
      ));
    }
    await _persistAll();
  }

  // --- Transactions ---

  Future<List<Accounts>> getTransactions({String? email}) async {
    await init();
    if (email == null) {
      return List<Accounts>.from(_transactions);
    }
    return _transactions
        .where((t) => t.email?.toLowerCase() == email.toLowerCase())
        .toList();
  }

  Future<Accounts> addTransaction(Accounts account) async {
    await init();
    final nextId = _transactions.isEmpty
        ? 1
        : _transactions
                .map((t) => t.id ?? 0)
                .reduce((a, b) => a > b ? a : b) +
            1;
    final entry = Accounts(
      id: nextId,
      datatype: account.datatype ?? 1,
      email: account.email ?? _currentUserEmail ?? defaultDemoEmail,
      date: account.date,
      category: account.category ?? 0,
      amount: account.amount ?? 0,
      memo: account.memo ?? '',
    );
    _transactions.add(entry);
    await _persistAll();
    return entry;
  }

  Future<void> updateTransaction(Accounts updated) async {
    await init();
    final idx = _transactions.indexWhere((t) => t.id == updated.id);
    if (idx != -1) {
      _transactions[idx] = updated;
      await _persistAll();
    }
  }

  Future<void> deleteTransaction(int id) async {
    await init();
    _transactions.removeWhere((t) => t.id == id);
    await _persistAll();
  }

  /// Bulk-imports transactions while skipping exact duplicates.
  /// Returns `(addedCount, duplicateCount)`.
  Future<({int added, int duplicates})> importTransactions(
    List<Accounts> incoming,
  ) async {
    await init();
    String fingerprint(Accounts a) =>
        '${(a.email ?? '').toLowerCase()}|${a.date ?? ''}|${a.datatype ?? 1}|${a.category ?? 0}|${a.amount ?? 0}|${(a.memo ?? '').trim().toLowerCase()}';

    final existingKeys = _transactions.map(fingerprint).toSet();
    int nextId = _transactions.isEmpty
        ? 1
        : _transactions
                .map((t) => t.id ?? 0)
                .reduce((a, b) => a > b ? a : b) +
            1;

    int added = 0;
    int duplicates = 0;

    for (final item in incoming) {
      final normalized = Accounts(
        id: nextId,
        datatype: item.datatype ?? 1,
        email: item.email ?? _currentUserEmail ?? defaultDemoEmail,
        date: item.date,
        category: item.category ?? 0,
        amount: item.amount ?? 0,
        memo: item.memo ?? '',
      );
      final key = fingerprint(normalized);
      if (existingKeys.contains(key)) {
        duplicates++;
        continue;
      }
      existingKeys.add(key);
      _transactions.add(normalized);
      nextId++;
      added++;
    }

    if (added > 0) {
      await _persistAll();
    }
    return (added: added, duplicates: duplicates);
  }
}
