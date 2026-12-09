import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/Model/account_api_model/accounts.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/repository/auth.dart';
import 'package:vault_quest/res/catagory_list.dart';
import 'package:vault_quest/res/gradient_colors.dart';
import 'package:vault_quest/utils/Components/details_widget.dart';
import 'package:vault_quest/utils/utils.dart';

class DetailsChart extends StatefulWidget {
  const DetailsChart({super.key});

  @override
  State<DetailsChart> createState() => _DetailsChartState();
}

class _DetailsChartState extends State<DetailsChart>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  Map<String, double> incomeMap = {'No Data': 0};
  Map<String, double> spendingMap = {'No Data': 0};
  Map<String, double> assetsMap = {'No Data': 0};

  final colorList = <Color>[
    const Color(0xfffdcb6e),
    const Color(0xff0984e3),
    const Color(0xff910c0c),
    const Color(0xff6c5ce7),
    const Color(0xffe17055),
  ];

  List<Accounts> userAssetsList = [];
  List<Accounts> cat1List = [];
  List<Accounts> cat2List = [];
  List<Accounts> cat3List = [];
  List<DateTime> dateTimeList = [];
  int dateIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadLocalData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadLocalData() async {
    final email = Auth().currentUser?.email ?? LocalDatabase.defaultDemoEmail;
    final items = await LocalDatabase.instance.getTransactions(email: email);

    final months = <String, DateTime>{};
    for (final item in items) {
      final parsed = DateTime.tryParse(item.date ?? '');
      if (parsed != null) {
        final key = DateFormat('yyyy-MM').format(parsed);
        months.putIfAbsent(key, () => DateTime(parsed.year, parsed.month, 1));
      }
    }

    final sortedMonths = months.values.toList()..sort();

    if (!mounted) return;
    setState(() {
      userAssetsList = items;
      dateTimeList = sortedMonths;
      dateIndex = sortedMonths.isEmpty ? 0 : sortedMonths.length - 1;
    });

    _applyMonthFilter(dateIndex);
  }

  void _applyMonthFilter(int index) {
    final filtered = dateTimeList.isEmpty
        ? <Accounts>[]
        : userAssetsList.where((item) {
            final parsed = DateTime.tryParse(item.date ?? '');
            final target = dateTimeList[index];
            return parsed != null &&
                parsed.year == target.year &&
                parsed.month == target.month;
          }).toList();

    final nextIncomeList = <Accounts>[];
    final nextSpendingList = <Accounts>[];
    final nextAssetsList = <Accounts>[];
    final nextIncomeMap = <String, double>{};
    final nextSpendingMap = <String, double>{};
    final nextAssetsMap = <String, double>{};

    for (final item in filtered) {
      final catIdx = (item.category ?? 0).clamp(0, category_data.length - 1);
      final catName = category_data[catIdx];
      final value = (item.amount ?? 0).toDouble();

      if (item.datatype == 0) {
        nextIncomeList.add(item);
        nextIncomeMap[catName] = (nextIncomeMap[catName] ?? 0) + value;
      } else if (item.datatype == 1) {
        nextSpendingList.add(item);
        nextSpendingMap[catName] = (nextSpendingMap[catName] ?? 0) + value;
      } else if (item.datatype == 2) {
        nextAssetsList.add(item);
        nextAssetsMap[catName] = (nextAssetsMap[catName] ?? 0) + value;
      }
    }

    setState(() {
      dateIndex = index;
      cat1List = nextIncomeList;
      cat2List = nextSpendingList;
      cat3List = nextAssetsList;
      incomeMap = nextIncomeMap.isEmpty ? {'No Data': 0} : nextIncomeMap;
      spendingMap = nextSpendingMap.isEmpty ? {'No Data': 0} : nextSpendingMap;
      assetsMap = nextAssetsMap.isEmpty ? {'No Data': 0} : nextAssetsMap;
    });
  }

  Widget _buildAccountList(List<Accounts> items, TextTheme textTheme) {
    if (items.isEmpty) {
      return Center(
        child: Text('No entries for this month', style: textTheme.bodyMedium),
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final catIdx = (item.category ?? 0).clamp(0, category_data.length - 1);
        return Card(
          margin: EdgeInsets.symmetric(
            horizontal: MediaQuery.of(context).size.width * 0.08,
            vertical: MediaQuery.of(context).size.height * 0.01,
          ),
          child: ListTile(
            leading: Container(
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorList[catIdx % colorList.length],
              ),
            ),
            title: Text(category_data[catIdx], style: textTheme.bodyMedium),
            trailing: Text(
              '¥ ${item.amount ?? 0}',
              style: textTheme.bodyMedium,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.0,
        title: Text("Details", style: textTheme.bodyLarge),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.colorPrime),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(10.0, 0, 10.0, 0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: AppColors.colorTextW,
                border: Border.all(width: 2, color: AppColors.colorPrime),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  IconButton(
                    onPressed: () {
                      if (dateIndex > 0) {
                        _applyMonthFilter(dateIndex - 1);
                      }
                    },
                    icon: const Icon(Icons.arrow_back_ios,
                        color: AppColors.colorBtn),
                  ),
                  spaceWidth(context: context, size: 20.0),
                  Text(
                    dateTimeList.isNotEmpty
                        ? DateFormat('yyyy-MM').format(dateTimeList[dateIndex])
                        : 'YYYY-MM',
                    style: textTheme.bodyLarge,
                  ),
                  spaceWidth(context: context, size: 20.0),
                  IconButton(
                    onPressed: () {
                      if (dateIndex < dateTimeList.length - 1) {
                        _applyMonthFilter(dateIndex + 1);
                      }
                    },
                    icon: const Icon(Icons.arrow_forward_ios,
                        color: AppColors.colorBtn),
                  ),
                ],
              ),
            ),
          ),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 5,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.colorCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                labelColor: AppColors.colorTextW,
                unselectedLabelColor: AppColors.colorTextB,
                indicator: buttonGradient(),
                controller: _tabController,
                isScrollable: false,
                tabs: const [
                  Tab(text: "Income"),
                  Tab(text: "Spending"),
                  Tab(text: "Assets"),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: <Widget>[
                Center(
                  child: PieCustom(
                    context: context,
                    index: 0,
                    map: incomeMap,
                    colorList: colorList,
                  ),
                ),
                Center(
                  child: PieCustom(
                    context: context,
                    index: 1,
                    map: spendingMap,
                    colorList: colorList,
                  ),
                ),
                Center(
                  child: PieCustom(
                    context: context,
                    index: 2,
                    map: assetsMap,
                    colorList: colorList,
                  ),
                ),
              ],
            ),
          ),
          spaceHeight(context: context, size: 20),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: <Widget>[
                _buildAccountList(cat1List, textTheme),
                _buildAccountList(cat2List, textTheme),
                _buildAccountList(cat3List, textTheme),
              ],
            ),
          ),
          spaceHeight(context: context, size: 20),
        ],
      ),
    );
  }
}
