// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class CoreLocalizationsEn extends CoreLocalizations {
  CoreLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Enter your phone number and we\'ll text you a code';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneInvalid => 'Enter the 9 digits of the number';

  @override
  String get getCode => 'Get code';

  @override
  String get codeTitle => 'SMS code';

  @override
  String codeSentTo(String phone) {
    return 'We sent a code to $phone';
  }

  @override
  String get codeLabel => 'Code';

  @override
  String get confirm => 'Confirm';

  @override
  String resendIn(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String get resend => 'Send a new code';

  @override
  String get codeResent => 'New code sent';

  @override
  String get changePhone => 'Change number';

  @override
  String get registerTitle => 'Sign up';

  @override
  String get registerSubtitle => 'What should we call you?';

  @override
  String get existingAccountNote =>
      'This number already has an account in another of our apps. The same account will be used.';

  @override
  String get firstName => 'First name';

  @override
  String get lastNameOptional => 'Last name (optional)';

  @override
  String get lastName => 'Last name';

  @override
  String get emailOptional => 'Email (optional)';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get firstNameRequired => 'Enter your first name';

  @override
  String get registerButton => 'Sign up';

  @override
  String get profileTitle => 'Profile';

  @override
  String get personalData => 'Personal details';

  @override
  String get noName => 'No name';

  @override
  String get logout => 'Log out';

  @override
  String get logoutConfirm => 'Log out of your account?';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get retry => 'Retry';

  @override
  String get delete => 'Delete';

  @override
  String get addressesTitle => 'My addresses';

  @override
  String get addressesEmpty => 'No addresses yet';

  @override
  String get addAddress => 'Add address';

  @override
  String get editAddress => 'Edit address';

  @override
  String get addressLine => 'Address';

  @override
  String get addressLineHint => 'Street, building';

  @override
  String get addressRequired => 'Enter the address';

  @override
  String get entranceComment => 'Entrance, floor, apartment, intercom';

  @override
  String get customLabel => 'Name';

  @override
  String get defaultAddress => 'Default';

  @override
  String get makeDefault => 'Default address';

  @override
  String get deleteAddressConfirm => 'Delete this address?';

  @override
  String get tabHome => 'Home';

  @override
  String get tabOrders => 'Orders';

  @override
  String get tabProfile => 'Profile';

  @override
  String hello(String name) {
    return 'Hello, $name!';
  }

  @override
  String get helloNoName => 'Hello!';

  @override
  String get buyerHomeEmpty => 'Offers from stores near you will appear here soon.';

  @override
  String get courierHomeEmpty => 'Delivery orders will appear here.';

  @override
  String get errNetwork => 'Can\'t reach the server. Check your connection.';

  @override
  String get errInvalidPhone => 'Use a Kyrgyz mobile number, e.g. +996 555 123 456';

  @override
  String get errTooManyRequests => 'Too many code requests. Try again later.';

  @override
  String errTooManyRequestsWait(int seconds) {
    return 'Too many code requests. Try again in $seconds s.';
  }

  @override
  String get errSmsFailed => 'Couldn\'t send the SMS. Try again later.';

  @override
  String get errInvalidCode => 'Wrong code';

  @override
  String get errCodeExpired => 'The code has expired. Request a new one.';

  @override
  String get errTooManyAttempts => 'Too many attempts. Request a new code.';

  @override
  String get errUserBlocked => 'Your account is blocked. Contact support.';

  @override
  String get errAlreadyRegistered => 'You\'re already registered. Sign in again.';

  @override
  String get errSessionExpired => 'Your session has expired. Sign in again.';

  @override
  String get errInvalidEmail => 'Invalid email';

  @override
  String get errInvalidName => 'The name is too long';

  @override
  String get errInvalidAddress => 'Enter the address (up to 512 characters)';

  @override
  String get errNotFound => 'Not found. It may have been deleted.';

  @override
  String get errUnknown => 'Something went wrong. Try again.';
}
