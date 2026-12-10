import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'package:vault_quest/l10n/app_localizations_en.dart';
import 'package:vault_quest/l10n/app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
  ];

  /// The current Language
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get language;

  /// No description provided for @loginText.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginText;

  /// No description provided for @signUpTextSpace.
  ///
  /// In en, this message translates to:
  /// **' Sign Up'**
  String get signUpTextSpace;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @otp.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get otp;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Phone Number'**
  String get enterPhoneNumber;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter Email'**
  String get enterEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signUpText.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUpText;

  /// No description provided for @forgetPasswordQuestions.
  ///
  /// In en, this message translates to:
  /// **'Forget password?'**
  String get forgetPasswordQuestions;

  /// No description provided for @haveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account?'**
  String get haveAnAccount;

  /// No description provided for @forgetPassword.
  ///
  /// In en, this message translates to:
  /// **'Forget Password'**
  String get forgetPassword;

  /// No description provided for @continueButtonText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButtonText;

  /// No description provided for @reviewConfirm.
  ///
  /// In en, this message translates to:
  /// **'We will review and confirm.'**
  String get reviewConfirm;

  /// No description provided for @readyToPickup.
  ///
  /// In en, this message translates to:
  /// **'Notify when ready to pickup.'**
  String get readyToPickup;

  /// No description provided for @cameraText.
  ///
  /// In en, this message translates to:
  /// **'CAMERA'**
  String get cameraText;

  /// No description provided for @galleryText.
  ///
  /// In en, this message translates to:
  /// **'GALLERY'**
  String get galleryText;

  /// No description provided for @cancelText.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get cancelText;

  /// No description provided for @whatIsValid.
  ///
  /// In en, this message translates to:
  /// **'What is valid prescription?'**
  String get whatIsValid;

  /// No description provided for @uploadClearPicture.
  ///
  /// In en, this message translates to:
  /// **'Upload clear picture of prescription.'**
  String get uploadClearPicture;

  /// No description provided for @dateOfPrescription.
  ///
  /// In en, this message translates to:
  /// **'Date of prescription must be visible.'**
  String get dateOfPrescription;

  /// No description provided for @doctorDetails.
  ///
  /// In en, this message translates to:
  /// **'Doctor details must be visible.'**
  String get doctorDetails;

  /// No description provided for @patientDetails.
  ///
  /// In en, this message translates to:
  /// **'Patient details must be readable.'**
  String get patientDetails;

  /// No description provided for @medicineList.
  ///
  /// In en, this message translates to:
  /// **'Medicine list must be readable.'**
  String get medicineList;

  /// No description provided for @notificationsText.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsText;

  /// No description provided for @settingsText.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsText;

  /// No description provided for @profileText.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileText;

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'About VaultQuest'**
  String get aboutText;

  /// No description provided for @contactText.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactText;

  /// No description provided for @privacyText.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyText;

  /// No description provided for @termsText.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsText;

  /// No description provided for @logoutText.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutText;

  /// No description provided for @orderListText.
  ///
  /// In en, this message translates to:
  /// **'Order List'**
  String get orderListText;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @pendingOrderDetails.
  ///
  /// In en, this message translates to:
  /// **'Pending Order Details'**
  String get pendingOrderDetails;

  /// No description provided for @viewMore.
  ///
  /// In en, this message translates to:
  /// **'view more'**
  String get viewMore;

  /// No description provided for @rejectText.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectText;

  /// No description provided for @approveText.
  ///
  /// In en, this message translates to:
  /// **'Approve & Pay'**
  String get approveText;

  /// No description provided for @printText.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printText;

  /// No description provided for @subTotalText.
  ///
  /// In en, this message translates to:
  /// **'Sub Total'**
  String get subTotalText;

  /// No description provided for @taxText.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get taxText;

  /// No description provided for @totalTaxText.
  ///
  /// In en, this message translates to:
  /// **'Total (Inc. Tax)'**
  String get totalTaxText;

  /// No description provided for @paidWith.
  ///
  /// In en, this message translates to:
  /// **'Paid With'**
  String get paidWith;

  /// No description provided for @paypalText.
  ///
  /// In en, this message translates to:
  /// **'Paypal'**
  String get paypalText;

  /// No description provided for @orderId.
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get orderId;

  /// No description provided for @hospitalName.
  ///
  /// In en, this message translates to:
  /// **'Hospital Name'**
  String get hospitalName;

  /// No description provided for @departmentName.
  ///
  /// In en, this message translates to:
  /// **'Department Name'**
  String get departmentName;

  /// No description provided for @doctorName.
  ///
  /// In en, this message translates to:
  /// **'Doctor Name'**
  String get doctorName;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @firstNameText.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstNameText;

  /// No description provided for @lastNameText.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastNameText;

  /// No description provided for @phoneText.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneText;

  /// No description provided for @emailText.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailText;

  /// No description provided for @addressText.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressText;

  /// No description provided for @emailAddressText.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddressText;

  /// No description provided for @confirmPasswordText.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordText;

  /// No description provided for @moreUploadText.
  ///
  /// In en, this message translates to:
  /// **'More Upload'**
  String get moreUploadText;

  /// No description provided for @submitText.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitText;

  /// No description provided for @prescriptionText.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get prescriptionText;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLogin;

  /// No description provided for @uploadInsuranceTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Insurance'**
  String get uploadInsuranceTitle;

  /// No description provided for @uploadInsurance.
  ///
  /// In en, this message translates to:
  /// **'Upload Insurance'**
  String get uploadInsurance;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @after.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get after;

  /// No description provided for @before.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get before;

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @insurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance (-)'**
  String get insurance;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get day;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noInternet;

  /// No description provided for @connectToInternet.
  ///
  /// In en, this message translates to:
  /// **'connect to internet to use this app'**
  String get connectToInternet;

  /// No description provided for @enterPhoneNumberAlart.
  ///
  /// In en, this message translates to:
  /// **'Please enter phone number'**
  String get enterPhoneNumberAlart;

  /// No description provided for @enterEmailAlert.
  ///
  /// In en, this message translates to:
  /// **'Please enter email'**
  String get enterEmailAlert;

  /// No description provided for @enterValidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get enterValidPhoneNumber;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter password'**
  String get enterPassword;

  /// No description provided for @sixDigitPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a 6-digit password'**
  String get sixDigitPassword;

  /// No description provided for @requiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields'**
  String get requiredFields;

  /// No description provided for @validCountryCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid country code'**
  String get validCountryCode;

  /// No description provided for @incorrectVerification.
  ///
  /// In en, this message translates to:
  /// **'Incorrect verification code'**
  String get incorrectVerification;

  /// No description provided for @validEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get validEmailAddress;

  /// No description provided for @passwordConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter password and confirm password'**
  String get passwordConfirmPassword;

  /// No description provided for @atLeastSixCharacters.
  ///
  /// In en, this message translates to:
  /// **'Password should be at least 6 characters long'**
  String get atLeastSixCharacters;

  /// No description provided for @passwordsNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsNotMatch;

  /// No description provided for @loginSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Login Successfully'**
  String get loginSuccessfully;

  /// No description provided for @logoutSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Logout Successfully'**
  String get logoutSuccessfully;

  /// No description provided for @signupSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Signup Successfully'**
  String get signupSuccessfully;

  /// No description provided for @uploadedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Prescription Uploaded Successfully'**
  String get uploadedSuccessfully;

  /// No description provided for @updateSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Update Successfully'**
  String get updateSuccessfully;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order Cancelled'**
  String get orderCancelled;

  /// No description provided for @passwordUpdateSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Password Update Successfully'**
  String get passwordUpdateSuccessfully;

  /// No description provided for @profileUpdateSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile Update Successfully'**
  String get profileUpdateSuccessfully;

  /// No description provided for @rejectOrder.
  ///
  /// In en, this message translates to:
  /// **'Do you want to reject the order?'**
  String get rejectOrder;

  /// No description provided for @oKReject.
  ///
  /// In en, this message translates to:
  /// **'Press OK to reject the order.'**
  String get oKReject;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @line.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get line;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @approvePendingOrder.
  ///
  /// In en, this message translates to:
  /// **'Approve Pending Order'**
  String get approvePendingOrder;

  /// No description provided for @lineAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Please connect your line account'**
  String get lineAlertTitle;

  /// No description provided for @lineAlertDescription.
  ///
  /// In en, this message translates to:
  /// **'Please connect with us on Line to access our support.'**
  String get lineAlertDescription;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not Connected'**
  String get notConnected;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skipInsurance.
  ///
  /// In en, this message translates to:
  /// **'Skip Insurance'**
  String get skipInsurance;

  /// No description provided for @submitWithoutInsurance.
  ///
  /// In en, this message translates to:
  /// **'Do you want to submit without insurance image?'**
  String get submitWithoutInsurance;

  /// No description provided for @paymentApproved.
  ///
  /// In en, this message translates to:
  /// **'Payment has been approved'**
  String get paymentApproved;

  /// No description provided for @cameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera permission'**
  String get cameraPermission;

  /// No description provided for @galleryPermission.
  ///
  /// In en, this message translates to:
  /// **'Gallery permission'**
  String get galleryPermission;

  /// No description provided for @enableCameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Please enable \'Camera permission\' in the app settings to use this feature.'**
  String get enableCameraPermission;

  /// No description provided for @enableGalleryPermission.
  ///
  /// In en, this message translates to:
  /// **'Please enable \'Gallery permission\' in the app settings to use this feature.'**
  String get enableGalleryPermission;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @uploadPrescriptionHomeText.
  ///
  /// In en, this message translates to:
  /// **'Upload Prescription.'**
  String get uploadPrescriptionHomeText;

  /// No description provided for @saveText.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveText;

  /// No description provided for @readytoPickUpText.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Deliver'**
  String get readytoPickUpText;

  /// No description provided for @newPasswordText.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordText;

  /// No description provided for @enterNewPasswordText.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get enterNewPasswordText;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
