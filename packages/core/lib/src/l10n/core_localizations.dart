import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'core_localizations_en.dart';
import 'core_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of CoreLocalizations
/// returned by `CoreLocalizations.of(context)`.
///
/// Applications need to include `CoreLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/core_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: CoreLocalizations.localizationsDelegates,
///   supportedLocales: CoreLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the CoreLocalizations.supportedLocales
/// property.
abstract class CoreLocalizations {
  CoreLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static CoreLocalizations of(BuildContext context) {
    return Localizations.of<CoreLocalizations>(context, CoreLocalizations)!;
  }

  static const LocalizationsDelegate<CoreLocalizations> delegate = _CoreLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('ru')];

  /// No description provided for @loginTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите номер телефона — мы отправим SMS с кодом'**
  String get loginSubtitle;

  /// No description provided for @phoneLabel.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get phoneLabel;

  /// No description provided for @phoneInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Введите 9 цифр номера'**
  String get phoneInvalid;

  /// No description provided for @getCode.
  ///
  /// In ru, this message translates to:
  /// **'Получить код'**
  String get getCode;

  /// No description provided for @codeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Код из SMS'**
  String get codeTitle;

  /// No description provided for @codeSentTo.
  ///
  /// In ru, this message translates to:
  /// **'Мы отправили код на {phone}'**
  String codeSentTo(String phone);

  /// No description provided for @codeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Код'**
  String get codeLabel;

  /// No description provided for @confirm.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get confirm;

  /// No description provided for @resendIn.
  ///
  /// In ru, this message translates to:
  /// **'Отправить снова через {seconds} с'**
  String resendIn(int seconds);

  /// No description provided for @resend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код ещё раз'**
  String get resend;

  /// No description provided for @codeResent.
  ///
  /// In ru, this message translates to:
  /// **'Новый код отправлен'**
  String get codeResent;

  /// No description provided for @changePhone.
  ///
  /// In ru, this message translates to:
  /// **'Изменить номер'**
  String get changePhone;

  /// No description provided for @registerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Как к вам обращаться?'**
  String get registerSubtitle;

  /// No description provided for @existingAccountNote.
  ///
  /// In ru, this message translates to:
  /// **'Этот номер уже зарегистрирован в другом нашем приложении. Будет использован тот же аккаунт.'**
  String get existingAccountNote;

  /// No description provided for @firstName.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get firstName;

  /// No description provided for @lastNameOptional.
  ///
  /// In ru, this message translates to:
  /// **'Фамилия (необязательно)'**
  String get lastNameOptional;

  /// No description provided for @lastName.
  ///
  /// In ru, this message translates to:
  /// **'Фамилия'**
  String get lastName;

  /// No description provided for @emailOptional.
  ///
  /// In ru, this message translates to:
  /// **'Email (необязательно)'**
  String get emailOptional;

  /// No description provided for @email.
  ///
  /// In ru, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get phone;

  /// No description provided for @firstNameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите имя'**
  String get firstNameRequired;

  /// No description provided for @registerButton.
  ///
  /// In ru, this message translates to:
  /// **'Зарегистрироваться'**
  String get registerButton;

  /// No description provided for @profileTitle.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profileTitle;

  /// No description provided for @personalData.
  ///
  /// In ru, this message translates to:
  /// **'Личные данные'**
  String get personalData;

  /// No description provided for @noName.
  ///
  /// In ru, this message translates to:
  /// **'Без имени'**
  String get noName;

  /// No description provided for @logout.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get logoutConfirm;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In ru, this message translates to:
  /// **'Сохранено'**
  String get saved;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @addressesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мои адреса'**
  String get addressesTitle;

  /// No description provided for @addressesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Адресов пока нет'**
  String get addressesEmpty;

  /// No description provided for @addAddress.
  ///
  /// In ru, this message translates to:
  /// **'Добавить адрес'**
  String get addAddress;

  /// No description provided for @editAddress.
  ///
  /// In ru, this message translates to:
  /// **'Изменить адрес'**
  String get editAddress;

  /// No description provided for @addressLine.
  ///
  /// In ru, this message translates to:
  /// **'Адрес'**
  String get addressLine;

  /// No description provided for @addressLineHint.
  ///
  /// In ru, this message translates to:
  /// **'Улица, дом'**
  String get addressLineHint;

  /// No description provided for @addressRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите адрес'**
  String get addressRequired;

  /// No description provided for @entranceComment.
  ///
  /// In ru, this message translates to:
  /// **'Подъезд, этаж, квартира, домофон'**
  String get entranceComment;

  /// No description provided for @customLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get customLabel;

  /// No description provided for @defaultAddress.
  ///
  /// In ru, this message translates to:
  /// **'Основной'**
  String get defaultAddress;

  /// No description provided for @makeDefault.
  ///
  /// In ru, this message translates to:
  /// **'Основной адрес'**
  String get makeDefault;

  /// No description provided for @deleteAddressConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить этот адрес?'**
  String get deleteAddressConfirm;

  /// No description provided for @tabHome.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get tabHome;

  /// No description provided for @tabOrders.
  ///
  /// In ru, this message translates to:
  /// **'Заказы'**
  String get tabOrders;

  /// No description provided for @tabProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get tabProfile;

  /// No description provided for @hello.
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте, {name}!'**
  String hello(String name);

  /// No description provided for @helloNoName.
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте!'**
  String get helloNoName;

  /// No description provided for @buyerHomeEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Скоро здесь появятся предложения магазинов рядом с вами.'**
  String get buyerHomeEmpty;

  /// No description provided for @courierHomeEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся заказы на доставку.'**
  String get courierHomeEmpty;

  /// No description provided for @errNetwork.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи с сервером. Проверьте интернет.'**
  String get errNetwork;

  /// No description provided for @errInvalidPhone.
  ///
  /// In ru, this message translates to:
  /// **'Нужен кыргызский мобильный номер, например +996 555 123 456'**
  String get errInvalidPhone;

  /// No description provided for @errTooManyRequests.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много запросов кода. Попробуйте позже.'**
  String get errTooManyRequests;

  /// No description provided for @errTooManyRequestsWait.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много запросов кода. Попробуйте через {seconds} с.'**
  String errTooManyRequestsWait(int seconds);

  /// No description provided for @errSmsFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отправить SMS. Попробуйте позже.'**
  String get errSmsFailed;

  /// No description provided for @errInvalidCode.
  ///
  /// In ru, this message translates to:
  /// **'Неверный код'**
  String get errInvalidCode;

  /// No description provided for @errCodeExpired.
  ///
  /// In ru, this message translates to:
  /// **'Код устарел. Запросите новый.'**
  String get errCodeExpired;

  /// No description provided for @errTooManyAttempts.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток. Запросите новый код.'**
  String get errTooManyAttempts;

  /// No description provided for @errUserBlocked.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт заблокирован. Обратитесь в поддержку.'**
  String get errUserBlocked;

  /// No description provided for @errAlreadyRegistered.
  ///
  /// In ru, this message translates to:
  /// **'Вы уже зарегистрированы. Войдите заново.'**
  String get errAlreadyRegistered;

  /// No description provided for @errSessionExpired.
  ///
  /// In ru, this message translates to:
  /// **'Сессия истекла. Войдите снова.'**
  String get errSessionExpired;

  /// No description provided for @errInvalidEmail.
  ///
  /// In ru, this message translates to:
  /// **'Неверный email'**
  String get errInvalidEmail;

  /// No description provided for @errInvalidName.
  ///
  /// In ru, this message translates to:
  /// **'Имя слишком длинное'**
  String get errInvalidName;

  /// No description provided for @errInvalidAddress.
  ///
  /// In ru, this message translates to:
  /// **'Введите адрес (до 512 символов)'**
  String get errInvalidAddress;

  /// No description provided for @errNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Не найдено. Возможно, уже удалено.'**
  String get errNotFound;

  /// No description provided for @errUnknown.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так. Попробуйте ещё раз.'**
  String get errUnknown;
}

class _CoreLocalizationsDelegate extends LocalizationsDelegate<CoreLocalizations> {
  const _CoreLocalizationsDelegate();

  @override
  Future<CoreLocalizations> load(Locale locale) {
    return SynchronousFuture<CoreLocalizations>(lookupCoreLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_CoreLocalizationsDelegate old) => false;
}

CoreLocalizations lookupCoreLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return CoreLocalizationsEn();
    case 'ru':
      return CoreLocalizationsRu();
  }

  throw FlutterError(
    'CoreLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
