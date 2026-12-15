import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vault_quest/features/home/controllers/home_controller.dart';
import 'package:vault_quest/data/models/accounts.dart';
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/repositories/auth_service.dart';
import 'package:vault_quest/core/constants/category_list.dart';
import 'package:vault_quest/core/theme/gradient_colors.dart';
import 'package:vault_quest/features/transactions/widgets/details_widget.dart';
import 'package:vault_quest/core/utils/utils.dart';

class MoreDetails extends StatefulWidget {
  const MoreDetails({super.key});

  @override
  State<MoreDetails> createState() => _MoreDetailsState();
}

class _MoreDetailsState extends State<MoreDetails> {
  final double fieldSpacing = 10;
  final HomeController homeController = Get.put(HomeController());

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();
  final TextEditingController _adminMemoController = TextEditingController();

  late SingleValueDropDownController _cnt;
  late DateTime _selectedDate;
  late int _selectedCategory;
  late int _selectedDatatype;

  @override
  void initState() {
    super.initState();
    _selectedDatatype = homeController.datatype.clamp(0, typeData.length - 1);
    _selectedCategory = clampCategory(
      _selectedDatatype,
      homeController.category,
    );
    _selectedDate = DateTime.tryParse(homeController.date) ?? DateTime.now();

    _amountController.text = homeController.amount.toString();
    _dateController.text = homeController.date.isNotEmpty
        ? homeController.date
        : DateFormat('yyyy-MM-dd').format(_selectedDate);
    _memoController.text = homeController.memo;

    _cnt = SingleValueDropDownController()
      ..dropDownValue = DropDownValueModel(
        name: categoryNameFor(_selectedDatatype, _selectedCategory),
        value: _selectedCategory,
      );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _dateController.dispose();
    _memoController.dispose();
    _adminMemoController.dispose();
    _cnt.dispose();
    super.dispose();
  }

  Future<void> _setDate(BuildContext context) async {
    final DateTime? datePicker = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1914),
      lastDate: DateTime(2040),
    );
    if (datePicker != null) {
      setState(() {
        _selectedDate = datePicker;
        _dateController.text = DateFormat('yyyy-MM-dd').format(datePicker);
      });
    }
  }

  Future<void> _updateEntry() async {
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.snackBarBad,
          behavior: SnackBarBehavior.floating,
          content: Text('Please enter a valid amount'),
        ),
      );
      return;
    }

    if (homeController.id != null) {
      final updated = Accounts(
        id: homeController.id,
        datatype: _selectedDatatype,
        email: Auth().currentUser?.email ?? LocalDatabase.defaultDemoEmail,
        date: _dateController.text.trim(),
        category: _selectedCategory,
        amount: amount,
        memo: _memoController.text.trim(),
      );
      await LocalDatabase.instance.updateTransaction(updated);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.snackBarGood,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
        content: Text('Transaction updated locally'),
      ),
    );
    Navigator.pop(context);
  }

  Future<void> _deleteEntry() async {
    if (homeController.id != null) {
      await LocalDatabase.instance.deleteTransaction(homeController.id!);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.snackBarBad,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
        content: Text('Transaction deleted'),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.colorCard,
        title: Text('More Details', style: textTheme.bodyLarge),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.colorPrime),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (homeController.id != null)
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.snackBarBad,
              ),
              onPressed: _deleteEntry,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              child: Column(
                children: <Widget>[
                  spaceHeight(context: context, size: fieldSpacing),
                  typeView(
                    context: context,
                    size: 0.4,
                    index: _selectedDatatype,
                  ),
                  textFieldHeading(text: "Account Type", context: context),
                  TextFormField(
                    initialValue: typeData[_selectedDatatype],
                    readOnly: true,
                    style: textTheme.bodyMedium,
                    decoration: const InputDecoration(),
                  ),
                  spaceHeight(context: context, size: fieldSpacing),
                  textFieldHeading(text: "Date", context: context),
                  TextFormField(
                    keyboardType: TextInputType.datetime,
                    readOnly: true,
                    controller: _dateController,
                    onTap: () => _setDate(context),
                    decoration: InputDecoration(hintText: _dateController.text),
                  ),
                  spaceHeight(context: context, size: fieldSpacing),
                  textFieldHeading(text: "Amount", context: context),
                  TextFormField(
                    keyboardType: TextInputType.number,
                    controller: _amountController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.currency_yen_rounded),
                      iconColor: AppColors.colorTextB,
                      prefixIconColor: AppColors.colorTextB,
                    ),
                  ),
                  spaceHeight(context: context, size: fieldSpacing),
                  textFieldHeading(text: "Category", context: context),
                  DropDownTextField(
                    controller: _cnt,
                    clearOption: false,
                    enableSearch: false,
                    searchDecoration: const InputDecoration(
                      hintText: "Select Category",
                    ),
                    dropDownItemCount: categoriesForType(_selectedDatatype)
                        .length,
                    dropDownList: List.generate(
                      categoriesForType(_selectedDatatype).length,
                      (i) => DropDownValueModel(
                        name: categoryNameFor(_selectedDatatype, i),
                        value: i,
                      ),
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
                  textFieldHeading(text: "Memo", context: context),
                  TextFormField(
                    keyboardType: TextInputType.text,
                    maxLength: 200,
                    controller: _memoController,
                    decoration: const InputDecoration(
                      helperMaxLines: 10,
                      hintText: 'Memo',
                    ),
                  ),
                  spaceHeight(context: context, size: 10),
                  customButton(
                    context: context,
                    text: "Update",
                    width: 0.7,
                    height: 0.05,
                    onTap: _updateEntry,
                  ),
                  spaceHeight(context: context, size: fieldSpacing),
                  textFieldHeading(text: "Notes", context: context),
                  TextFormField(
                    keyboardType: TextInputType.text,
                    maxLength: 200,
                    controller: _adminMemoController,
                    decoration: const InputDecoration(
                      helperMaxLines: 10,
                      hintText: 'Additional local notes',
                    ),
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
