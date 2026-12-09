import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/Controllers/home_controller.dart';
import 'package:vault_quest/Controllers/profile_controller.dart';
import 'package:vault_quest/Model/account_api_model/accounts.dart';
import 'package:vault_quest/Model/user_model.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/repository/auth.dart';
import 'package:vault_quest/res/catagory_list.dart';
import 'package:vault_quest/res/gradient_colors.dart';
import 'package:vault_quest/routes/routes_name.dart';
import 'package:vault_quest/utils/Components/user_profile_widgets.dart';
import 'package:vault_quest/utils/utils.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProfileController controller = Get.put(ProfileController());
  final HomeController homeController = Get.put(HomeController());
  final PageStorageBucket bucket = PageStorageBucket();

  bool _loading = true;
  double totalIncome = 0;
  double total = 0;
  double totalSpending = 0;
  List<Accounts> userAssetsList = [];
  List<Accounts> datedAccountList = [];
  List<DateTime> dateTimeList = [];
  int dateIndex = 0;

  Future<void> loadLocalTransactions() async {
    final email = Auth().currentUser?.email ?? LocalDatabase.defaultDemoEmail;
    final localAssets =
        await LocalDatabase.instance.getTransactions(email: email);

    double income = 0;
    double spending = 0;
    final months = <String, DateTime>{};

    for (final item in localAssets) {
      if (item.datatype == 0) {
        income += (item.amount ?? 0).toDouble();
      } else if (item.datatype == 1) {
        spending += (item.amount ?? 0).toDouble();
      }
      final parsed = DateTime.tryParse(item.date ?? '');
      if (parsed != null) {
        final key = DateFormat('yyyy-MM').format(parsed);
        months.putIfAbsent(key, () => DateTime(parsed.year, parsed.month, 1));
      }
    }

    final sortedMonths = months.values.toList()..sort();

    if (!mounted) return;
    setState(() {
      userAssetsList = localAssets;
      totalIncome = income;
      totalSpending = spending;
      total = income - spending;
      dateTimeList = sortedMonths;
      dateIndex = sortedMonths.isEmpty ? 0 : sortedMonths.length - 1;
      _loading = false;
    });

    if (sortedMonths.isNotEmpty) {
      _filterByMonth(dateIndex);
    } else {
      setState(() {
        datedAccountList = [];
      });
    }
  }

  void _filterByMonth(int index) {
    if (dateTimeList.isEmpty || index < 0 || index >= dateTimeList.length) {
      setState(() {
        datedAccountList = [];
      });
      return;
    }
    final target = dateTimeList[index];
    final filtered = userAssetsList.where((item) {
      final parsed = DateTime.tryParse(item.date ?? '');
      return parsed != null &&
          parsed.year == target.year &&
          parsed.month == target.month;
    }).toList();

    setState(() {
      datedAccountList = filtered;
      dateIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    loadLocalTransactions();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        elevation: 2.0,
        toolbarHeight: MediaQuery.of(context).size.width * .0002,
        title: const Text('VaultQuest'),
        centerTitle: false,
      ),
      body: PageStorage(
        bucket: bucket,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20.0, 0.0, 20.0, 0.0),
            child: Center(
              child: Column(
                children: <Widget>[
                  FutureBuilder<UserModel?>(
                    future: controller.getuserData(),
                    builder: (context, snapshot) {
                      final userName =
                          snapshot.data?.fullName ?? 'Vault Explorer';
                      return Column(
                        children: [
                          spaceHeight(context: context, size: 5),
                          Padding(
                            padding:
                                const EdgeInsets.fromLTRB(10.0, 0, 5.0, 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Text(userName, style: textTheme.bodyLarge),
                                spaceWidth(context: context, size: 1),
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.colorCard,
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                  child: IconButton(
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        RoutesName.pie_chart,
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.pie_chart,
                                      color: AppColors.colorBtn,
                                      size: 30.0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          spaceHeight(context: context, size: 2),
                          Container(
                            width: MediaQuery.of(context).size.width,
                            height: MediaQuery.of(context).size.width * 0.4,
                            decoration: gradientEffect(),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    'Total Balance of $userName',
                                    style: textTheme.headlineSmall,
                                  ),
                                  spaceHeight(context: context, size: 1),
                                  Text(
                                    '¥ ${total.toStringAsFixed(0)}',
                                    style: textTheme.headlineMedium,
                                  ),
                                  spaceHeight(context: context, size: 20),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: <Widget>[
                                      Column(
                                        children: [
                                          Text(
                                            'Total Income',
                                            style: textTheme.headlineSmall,
                                          ),
                                          spaceHeight(
                                              context: context, size: 5),
                                          Text(
                                            '¥ ${totalIncome.toStringAsFixed(0)}',
                                            style: textTheme.headlineMedium,
                                          ),
                                        ],
                                      ),
                                      Column(
                                        children: [
                                          Text(
                                            'Total Spending',
                                            style: textTheme.headlineSmall,
                                          ),
                                          spaceHeight(
                                              context: context, size: 5),
                                          Text(
                                            '¥ ${totalSpending.toStringAsFixed(0)}',
                                            style: textTheme.headlineMedium,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.only(top: 40.0),
                      child: SpinKitCircle(
                        color: AppColors.colorPrime,
                        size: 50.0,
                      ),
                    )
                  else if (dateTimeList.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40.0),
                      child: Text(
                        'No transactions yet. Tap + to add one!',
                        style: textTheme.bodyMedium,
                      ),
                    )
                  else
                    Column(
                      children: <Widget>[
                        spaceHeight(context: context, size: 20.0),
                        Padding(
                          padding:
                              const EdgeInsets.fromLTRB(10.0, 0, 10.0, 0),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.0),
                              color: AppColors.colorTextW,
                              border: Border.all(
                                width: 2,
                                color: AppColors.colorPrime,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: <Widget>[
                                IconButton(
                                  onPressed: () {
                                    if (dateIndex > 0) {
                                      _filterByMonth(dateIndex - 1);
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.arrow_back_ios,
                                    color: AppColors.colorBtn,
                                  ),
                                ),
                                spaceWidth(context: context, size: 20.0),
                                Text(
                                  DateFormat('yyyy-MM')
                                      .format(dateTimeList[dateIndex]),
                                  style: textTheme.bodyLarge,
                                ),
                                spaceWidth(context: context, size: 20.0),
                                IconButton(
                                  onPressed: () {
                                    if (dateIndex < dateTimeList.length - 1) {
                                      _filterByMonth(dateIndex + 1);
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.arrow_forward_ios,
                                    color: AppColors.colorBtn,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        spaceHeight(context: context, size: 20.0),
                        ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: datedAccountList.length,
                          itemBuilder: (context, index) {
                            final item = datedAccountList[index];
                            final catIdx = (item.category ?? 0)
                                .clamp(0, category_data.length - 1);
                            final dateStr = (item.date ?? '').length >= 10
                                ? item.date!.substring(0, 10)
                                : (item.date ?? '');
                            return Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(0.0, 8.0, 0.0, 8.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.colorCard,
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            category_data[catIdx],
                                            style: textTheme.bodyLarge,
                                          ),
                                          spaceHeight(
                                              context: context, size: 10.0),
                                          Text(
                                            dateStr,
                                            style: textTheme.bodyMedium,
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: <Widget>[
                                          Text(
                                            '¥ ${item.amount ?? 0}',
                                            style: textTheme.bodyLarge,
                                          ),
                                          spaceHeight(
                                              context: context, size: 5.0),
                                          CustomGridButton(
                                            context: context,
                                            text: "More >>",
                                            width: 0.15,
                                            height: 0.028,
                                            onTap: () async {
                                              homeController.id = item.id;
                                              homeController.index = index;
                                              homeController.date = dateStr;
                                              homeController.category = catIdx;
                                              homeController.datatype =
                                                  (item.datatype ?? 0).clamp(
                                                      0, type_data.length - 1);
                                              homeController.memo =
                                                  item.memo ?? '';
                                              homeController.amount =
                                                  item.amount ?? 0;
                                              await Navigator.pushNamed(
                                                context,
                                                RoutesName.details_page,
                                              );
                                              loadLocalTransactions();
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
