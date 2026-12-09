import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/Model/account_api_model/accounts.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/repository/auth.dart';
import 'package:vault_quest/res/catagory_list.dart';

import '../../res/gradient_colors.dart';
import '../../utils/utils.dart';

class Add_data extends StatefulWidget {
  const Add_data({super.key});

  @override
  State<Add_data> createState() => _Add_dataState();
}

class _Add_dataState extends State<Add_data> {
  double fieldSpacing = 10;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  int _selectedDataType = 1; // Default to Spending
  int _selectedCategory = 0; // Default to Food

  late SingleValueDropDownController _cnt;
  late SingleValueDropDownController _cnt2;

  @override
  void initState() {
    super.initState();
    _cnt = SingleValueDropDownController()
      ..dropDownValue = DropDownValueModel(
        name: type_data[_selectedDataType],
        value: _selectedDataType,
      );
    _cnt2 = SingleValueDropDownController()
      ..dropDownValue = DropDownValueModel(
        name: category_data[_selectedCategory],
        value: _selectedCategory,
      );
    _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _dateController.dispose();
    _memoController.dispose();
    _cnt.dispose();
    _cnt2.dispose();
    super.dispose();
  }

  Future<void> _setDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1914),
      lastDate: DateTime(2040),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _saveTransaction() async {
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.snackBarBad,
          behavior: SnackBarBehavior.floating,
          content: Text('Please enter a valid positive amount'),
        ),
      );
      return;
    }

    final entry = Accounts(
      datatype: _selectedDataType,
      email: Auth().currentUser?.email ?? LocalDatabase.defaultDemoEmail,
      date: _dateController.text.trim(),
      category: _selectedCategory,
      amount: amount,
      memo: _memoController.text.trim(),
    );

    await LocalDatabase.instance.addTransaction(entry);

    if (!mounted) return;
    _amountController.clear();
    _memoController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.snackBarGood,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
        content: Text('Transaction saved locally'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30.0, 8.0, 30.0, 8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              spaceHeight(context: context, size: fieldSpacing * 2.5),
              logoView(context: context, size: .25),
              spaceHeight(context: context, size: fieldSpacing * 2),
              Text('Add new account', style: textTheme.bodyLarge),
              spaceHeight(context: context, size: fieldSpacing),
              TextFieldHeading(text: "Data Type", context: context),
              DropDownTextField(
                controller: _cnt,
                clearOption: false,
                enableSearch: false,
                clearIconProperty: IconProperty(color: AppColors.colorBtn),
                searchDecoration:
                    const InputDecoration(hintText: "Select Type"),
                dropDownItemCount: type_data.length,
                dropDownList: List.generate(
                  type_data.length,
                  (i) => DropDownValueModel(name: type_data[i], value: i),
                ),
                onChanged: (val) {
                  if (val is DropDownValueModel) {
                    setState(() {
                      _selectedDataType = val.value as int;
                    });
                  }
                },
              ),
              spaceHeight(context: context, size: fieldSpacing),
              TextFieldHeading(text: "Transaction Date", context: context),
              TextFormField(
                keyboardType: TextInputType.datetime,
                readOnly: true,
                controller: _dateController,
                onTap: () => _setDate(context),
                decoration: InputDecoration(
                  hintText: _dateController.text,
                ),
              ),
              spaceHeight(context: context, size: fieldSpacing),
              TextFieldHeading(text: "Amount", context: context),
              TextFormField(
                keyboardType: TextInputType.number,
                controller: _amountController,
                decoration: const InputDecoration(
                  hintText: 'Enter a valid amount',
                ),
              ),
              spaceHeight(context: context, size: fieldSpacing),
              TextFieldHeading(text: "Category Type", context: context),
              DropDownTextField(
                controller: _cnt2,
                clearOption: false,
                enableSearch: false,
                searchDecoration:
                    const InputDecoration(hintText: "Select Category"),
                dropDownItemCount: category_data.length,
                dropDownList: List.generate(
                  category_data.length,
                  (i) => DropDownValueModel(name: category_data[i], value: i),
                ),
                onChanged: (val) {
                  if (val is DropDownValueModel) {
                    setState(() {
                      _selectedCategory = val.value as int;
                    });
                  }
                },
              ),
              spaceHeight(context: context, size: fieldSpacing),
              TextFieldHeading(text: "Memo", context: context),
              TextFormField(
                keyboardType: TextInputType.text,
                maxLength: 200,
                controller: _memoController,
                decoration: const InputDecoration(
                  helperMaxLines: 10,
                  hintText: 'About account',
                ),
              ),
              spaceHeight(context: context, size: fieldSpacing),
              customButton(
                context: context,
                text: "Add account",
                width: 0.7,
                height: 0.05,
                onTap: _saveTransaction,
              ),
              spaceHeight(context: context, size: fieldSpacing * 3),
            ],
          ),
        ),
      ),
    );
  }
}
