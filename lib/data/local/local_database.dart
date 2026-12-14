import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vault_quest/data/local/password_hasher.dart';
import 'package:vault_quest/data/local/vault_game_engine.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/data/models/user_model.dart';

class LocalUser {
  final String id;
  final String fullName;
  final String email;
  final String dob;

  /// Salted PBKDF2 hash of the password (see [PasswordHasher]).
  final String passwordHash;
  final String passwordSalt;

  const LocalUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.dob,
    required this.passwordHash,
    required this.passwordSalt,
  });

  /// Creates a user from a plain-text password, hashing it with a fresh salt.
  factory LocalUser.withPassword({
    required String id,
    required String fullName,
    required String email,
    required String dob,
    required String password,
  }) {
    final salt = PasswordHasher.newSalt();
    return LocalUser(
      id: id,
      fullName: fullName,
      email: email,
      dob: dob,
      passwordHash: PasswordHasher.hash(password, salt),
      passwordSalt: salt,
    );
  }

  bool checkPassword(String password) =>
      PasswordHasher.verify(password, passwordSalt, passwordHash);

  LocalUser copyWith({String? fullName, String? email, String? dob}) =>
      LocalUser(
        id: id,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        dob: dob ?? this.dob,
        passwordHash: passwordHash,
        passwordSalt: passwordSalt,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': fullName,
    'email': email,
    'dob': dob,
    'passwordHash': passwordHash,
    'passwordSalt': passwordSalt,
  };

  /// Whether [json] still holds a plain-text `password` from older versions.
  static bool isLegacyJson(Map<String, dynamic> json) =>
      json['passwordHash'] == null && json['password'] != null;

  factory LocalUser.fromJson(Map<String, dynamic> json) {
    if (isLegacyJson(json)) {
      return LocalUser.withPassword(
        id: json['id']?.toString() ?? '',
        fullName: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        dob: json['dob']?.toString() ?? '',
        password: json['password'].toString(),
      );
    }
    return LocalUser(
      id: json['id']?.toString() ?? '',
      fullName: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      dob: json['dob']?.toString() ?? '',
      passwordHash: json['passwordHash']?.toString() ?? '',
      passwordSalt: json['passwordSalt']?.toString() ?? '',
    );
  }

  UserModel toUserModel() =>
      UserModel(id: id, fullName: fullName, email: email, dob: dob);
}

/// Game and money settings that belong to one player.
class PlayerSettings {
  static const double defaultDailyBudget = 3000;
  static const String defaultCurrencySymbol = '¥';

  /// Day key for the starting budget: it applies to every day before the
  /// first change, so a change made today never touches earlier days.
  static const String sinceForever = '0000-01-01';

  double dailyBudget;
  String currencySymbol;

  /// Day key (`yyyy-MM-dd`) -> daily budget that took effect that day.
  final Map<String, double> budgetHistory;
  final Set<String> claimedQuests;

  PlayerSettings({
    required this.dailyBudget,
    required this.currencySymbol,
    required this.budgetHistory,
    required this.claimedQuests,
  });

  factory PlayerSettings.initial({
    double dailyBudget = defaultDailyBudget,
    String currencySymbol = defaultCurrencySymbol,
    Set<String>? claimedQuests,
  }) => PlayerSettings(
    dailyBudget: dailyBudget,
    currencySymbol: currencySymbol,
    budgetHistory: {sinceForever: dailyBudget},
    claimedQuests: claimedQuests ?? <String>{},
  );

  BudgetSchedule get budgetSchedule =>
      BudgetSchedule(budgetHistory, fallback: dailyBudget);

  Map<String, dynamic> toJson() => {
    'dailyBudget': dailyBudget,
    'currencySymbol': currencySymbol,
    'budgetHistory': budgetHistory,
    'claimedQuests': claimedQuests.toList(),
  };

  factory PlayerSettings.fromJson(Map<String, dynamic> json) {
    final budget =
        (json['dailyBudget'] as num?)?.toDouble() ?? defaultDailyBudget;
    final history = <String, double>{};
    final rawHistory = json['budgetHistory'];
    if (rawHistory is Map) {
      rawHistory.forEach((k, v) {
        if (v is num) history[k.toString()] = v.toDouble();
      });
    }
    if (history.isEmpty) {
      history[sinceForever] = budget;
    }
    return PlayerSettings(
      dailyBudget: budget,
      currencySymbol:
          json['currencySymbol']?.toString() ?? defaultCurrencySymbol,
      budgetHistory: history,
      claimedQuests: {
        ...((json['claimedQuests'] as List?) ?? const []).map(
          (e) => e.toString(),
        ),
      },
    );
  }
}

class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();

  static const _usersKey = 'vq_users';
  static const _currentUserEmailKey = 'vq_current_user_email';
  static const _transactionsKey = 'vq_transactions';
  static const _seededKey = 'vq_seeded_v1';
  static const _playerSettingsKey = 'vq_player_settings';
  static const _darkModeKey = 'vq_dark_mode';

  // Device-wide keys used before settings became per-player; read once to
  // migrate and then removed.
  static const _legacyDailyBudgetKey = 'vq_daily_budget';
  static const _legacyCurrencySymbolKey = 'vq_currency_symbol';
  static const _legacyClaimedQuestsKey = 'vq_claimed_quests';

  static const String defaultDemoEmail = 'player@vaultquest.local';

  final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);

  SharedPreferences? _prefs;
  final List<LocalUser> _users = [];
  final List<Accounts> _transactions = [];
  String? _currentUserEmail;

  /// Per-player settings keyed by lower-case email.
  final Map<String, PlayerSettings> _settings = {};

  /// Dark mode stays device-wide: it also styles the login screen, which is
  /// shown before anyone is signed in.
  bool _darkMode = false;
  bool _initialized = false;
  bool _needsPersist = false;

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
      if (_needsPersist) {
        await _persistAll();
        await _removeLegacyKeys();
        _needsPersist = false;
      }
    }
    _initialized = true;
  }

  /// Forgets all in-memory state so the next [init] reloads from storage.
  @visibleForTesting
  void debugReset() {
    _prefs = null;
    _users.clear();
    _transactions.clear();
    _settings.clear();
    _currentUserEmail = null;
    _darkMode = false;
    _initialized = false;
    _needsPersist = false;
  }

  Future<void> _removeLegacyKeys() async {
    await _prefs?.remove(_legacyDailyBudgetKey);
    await _prefs?.remove(_legacyCurrencySymbolKey);
    await _prefs?.remove(_legacyClaimedQuestsKey);
  }

  void _seedDefaults() {
    _users
      ..clear()
      ..add(
        LocalUser.withPassword(
          id: 'local-user-1',
          fullName: 'Vault Explorer',
          email: defaultDemoEmail,
          dob: '01-01-2000',
          password: 'password',
        ),
      );

    _currentUserEmail = defaultDemoEmail;
    _settings
      ..clear()
      ..[_key(defaultDemoEmail)] = PlayerSettings.initial();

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
      for (final e in decoded) {
        final map = e as Map<String, dynamic>;
        // Older versions stored plain-text passwords; fromJson hashes them.
        if (LocalUser.isLegacyJson(map)) _needsPersist = true;
        _users.add(LocalUser.fromJson(map));
      }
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
    _darkMode = _prefs?.getBool(_darkModeKey) ?? false;

    _settings.clear();
    final settingsRaw = _prefs?.getString(_playerSettingsKey);
    if (settingsRaw != null) {
      final decoded = json.decode(settingsRaw) as Map<String, dynamic>;
      decoded.forEach((email, value) {
        _settings[_key(email)] = PlayerSettings.fromJson(
          value as Map<String, dynamic>,
        );
      });
    } else {
      _migrateLegacySettings();
    }
  }

  /// Older versions kept one budget, currency and claimed-quest list for the
  /// whole device. Every existing player inherits the budget and currency;
  /// the claimed quests go to the player who was signed in (or the demo
  /// player), since only one person could have claimed them.
  void _migrateLegacySettings() {
    final budget =
        _prefs?.getDouble(_legacyDailyBudgetKey) ??
        PlayerSettings.defaultDailyBudget;
    final currency =
        _prefs?.getString(_legacyCurrencySymbolKey) ??
        PlayerSettings.defaultCurrencySymbol;
    final claimed = {...?_prefs?.getStringList(_legacyClaimedQuestsKey)};

    final owner =
        _currentUserEmail ??
        (_users.any((u) => _key(u.email) == _key(defaultDemoEmail))
            ? defaultDemoEmail
            : (_users.isNotEmpty ? _users.first.email : null));

    for (final user in _users) {
      final isOwner = owner != null && _key(user.email) == _key(owner);
      _settings[_key(user.email)] = PlayerSettings.initial(
        dailyBudget: budget,
        currencySymbol: currency,
        claimedQuests: isOwner ? claimed : null,
      );
    }
    _needsPersist = true;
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
    await _prefs?.setString(
      _playerSettingsKey,
      json.encode(_settings.map((k, v) => MapEntry(k, v.toJson()))),
    );
    await _prefs?.setBool(_darkModeKey, _darkMode);
    _notifyChanged();
  }

  static String _key(String email) => email.trim().toLowerCase();

  /// Settings of the signed-in player, created on first use.
  PlayerSettings? get _active {
    final email = _currentUserEmail;
    if (email == null) return null;
    return _settings.putIfAbsent(_key(email), PlayerSettings.initial);
  }

  // --- Game & Preference Settings ---
  // Budget, currency and quests belong to the signed-in player; when nobody
  // is signed in the getters return defaults and the setters do nothing.

  /// Today's daily spending limit.
  double get dailyBudget =>
      _active?.dailyBudget ?? PlayerSettings.defaultDailyBudget;

  /// Daily limits over time, so past days keep the budget they had.
  BudgetSchedule get budgetSchedule =>
      _active?.budgetSchedule ??
      BudgetSchedule.flat(PlayerSettings.defaultDailyBudget);

  String get currencySymbol =>
      _active?.currencySymbol ?? PlayerSettings.defaultCurrencySymbol;
  bool get isDarkMode => _darkMode;
  Set<String> get claimedQuests =>
      Set<String>.unmodifiable(_active?.claimedQuests ?? const <String>{});

  Future<void> setDailyBudget(double value) async {
    await init();
    final settings = _active;
    if (value <= 0 || settings == null) return;
    settings.dailyBudget = value;
    // Takes effect today; earlier days keep the budget they were played with.
    settings.budgetHistory[VaultGameEngine.dayKey(DateTime.now())] = value;
    await _persistAll();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    await init();
    final settings = _active;
    if (symbol.trim().isEmpty || settings == null) return;
    settings.currencySymbol = symbol.trim();
    await _persistAll();
  }

  Future<void> setDarkMode(bool enabled) async {
    await init();
    _darkMode = enabled;
    await _persistAll();
  }

  Future<bool> claimQuest(String questKey) async {
    await init();
    final settings = _active;
    if (settings == null || settings.claimedQuests.contains(questKey)) {
      return false;
    }
    settings.claimedQuests.add(questKey);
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
        if (!user.checkPassword(password)) {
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
    final user = LocalUser.withPassword(
      id: 'local-user-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim().isEmpty ? 'Vault Explorer' : fullName.trim(),
      email: email.trim(),
      dob: dob.trim(),
      password: password,
    );
    _users.add(user);
    _settings[_key(user.email)] = PlayerSettings.initial();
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

  /// Updates a user's profile (or adds one). Changing the email moves the
  /// user's transactions and settings to the new address.
  Future<void> upsertUser(UserModel model) async {
    await init();
    // Match by id first: matching by email could pick a different user when
    // the email is being changed to one that already exists.
    var idx = model.id == null
        ? -1
        : _users.indexWhere((u) => u.id == model.id);
    if (idx == -1 && model.email != null) {
      idx = _users.indexWhere((u) => _key(u.email) == _key(model.email!));
    }
    if (idx != -1) {
      final existing = _users[idx];
      final updatedEmail = model.email?.trim().isNotEmpty == true
          ? model.email!.trim()
          : existing.email;
      final oldKey = _key(existing.email);
      final newKey = _key(updatedEmail);

      if (oldKey != newKey) {
        final taken = _users.any(
          (u) => u.id != existing.id && _key(u.email) == newKey,
        );
        if (taken) {
          throw Exception('An account with this email already exists');
        }
        for (final tx in _transactions) {
          if (tx.email != null && _key(tx.email!) == oldKey) {
            tx.email = updatedEmail;
          }
        }
        final settings = _settings.remove(oldKey);
        if (settings != null) _settings[newKey] = settings;
      }

      _users[idx] = existing.copyWith(
        fullName: model.fullName?.trim().isNotEmpty == true
            ? model.fullName!.trim()
            : existing.fullName,
        email: updatedEmail,
        dob: model.dob?.trim() ?? existing.dob,
      );
      if (_currentUserEmail != null && _key(_currentUserEmail!) == oldKey) {
        _currentUserEmail = updatedEmail;
      }
    } else if (model.email != null) {
      _users.add(
        LocalUser.withPassword(
          id: model.id ?? 'local-user-${DateTime.now().millisecondsSinceEpoch}',
          fullName: model.fullName ?? 'Vault Explorer',
          email: model.email!,
          dob: model.dob ?? '',
          password: 'password',
        ),
      );
      _settings[_key(model.email!)] = PlayerSettings.initial();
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
        : _transactions.map((t) => t.id ?? 0).reduce((a, b) => a > b ? a : b) +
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
        : _transactions.map((t) => t.id ?? 0).reduce((a, b) => a > b ? a : b) +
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
