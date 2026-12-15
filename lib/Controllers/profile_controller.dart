import 'package:account_book/Controllers/user_controller.dart';
import 'package:account_book/Model/user_model.dart';
import 'package:account_book/Model/user_repository.dart';
import 'package:account_book/repository/auth.dart';
import 'package:get/get.dart';

import 'home_controller.dart';

class ProfileController extends GetxController{
  static ProfileController get instance => Get.find();
  UserController userController = Get.put(UserController());

  final _userRepo = Get.put(UserRepo());

  getuserData(){
    final email = Auth().currentUser?.email;
    if(email!= null){
      userController.userEmail=_userRepo.getUserDetails(email).toString();
      return _userRepo.getUserDetails(email);
    }
    else{
      Get.snackbar('Error', 'Login again');
    }
  }
  Future<List<UserModel>> getAllUser() async => await _userRepo.allUserInfo();


  updateRecord(UserModel user) async{
    await _userRepo.updateUser(user);
  }
  // DateTime? _date =DateTime.now();
  // DateTime _presentdate =DateTime.now();
  // String? _day = DateTime.now().day.toString();
  // String? _month = DateTime.now().month.toString();
  // String? _year = DateTime.now().year.toString();
  // Future<void> _setDate(BuildContext context) async {
  //   DateTime? _datePicker = await showDatePicker(
  //     context: context,
  //     initialDate: _presentdate,
  //     firstDate: DateTime(1914),
  //     lastDate: DateTime(2040),
  //
  //   ) ;
  //   if(_datePicker!=null &&_datePicker!=_date){
  //     setState(() {
  //       // _date=_datePicker;
  //       print(_date);  //pickedDate output format => 2021-03-10 00:00:00.000
  //       String formattedDate = DateFormat('dd-MM-yyyy').format(_datePicker);
  //       print(formattedDate);
  //       _day = _date?.day.toString();
  //       _month = _date?.month.toString();
  //       _year = _date?.year.toString();
  //       _dateController.text=formattedDate;
  //       print("$_day-$_month-$_year");
  //     });
  //   }
  // }

}