// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class CoreLocalizationsRu extends CoreLocalizations {
  CoreLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get loginTitle => 'Вход';

  @override
  String get loginSubtitle => 'Введите номер телефона — мы отправим SMS с кодом';

  @override
  String get phoneLabel => 'Номер телефона';

  @override
  String get phoneInvalid => 'Введите 9 цифр номера';

  @override
  String get getCode => 'Получить код';

  @override
  String get codeTitle => 'Код из SMS';

  @override
  String codeSentTo(String phone) {
    return 'Мы отправили код на $phone';
  }

  @override
  String get codeLabel => 'Код';

  @override
  String get confirm => 'Подтвердить';

  @override
  String resendIn(int seconds) {
    return 'Отправить снова через $seconds с';
  }

  @override
  String get resend => 'Отправить код ещё раз';

  @override
  String get codeResent => 'Новый код отправлен';

  @override
  String get changePhone => 'Изменить номер';

  @override
  String get registerTitle => 'Регистрация';

  @override
  String get registerSubtitle => 'Как к вам обращаться?';

  @override
  String get existingAccountNote =>
      'Этот номер уже зарегистрирован в другом нашем приложении. Будет использован тот же аккаунт.';

  @override
  String get firstName => 'Имя';

  @override
  String get lastNameOptional => 'Фамилия (необязательно)';

  @override
  String get lastName => 'Фамилия';

  @override
  String get emailOptional => 'Email (необязательно)';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Телефон';

  @override
  String get firstNameRequired => 'Введите имя';

  @override
  String get registerButton => 'Зарегистрироваться';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get personalData => 'Личные данные';

  @override
  String get noName => 'Без имени';

  @override
  String get logout => 'Выйти';

  @override
  String get logoutConfirm => 'Выйти из аккаунта?';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get saved => 'Сохранено';

  @override
  String get retry => 'Повторить';

  @override
  String get delete => 'Удалить';

  @override
  String get addressesTitle => 'Мои адреса';

  @override
  String get addressesEmpty => 'Адресов пока нет';

  @override
  String get addAddress => 'Добавить адрес';

  @override
  String get editAddress => 'Изменить адрес';

  @override
  String get addressLine => 'Адрес';

  @override
  String get addressLineHint => 'Улица, дом';

  @override
  String get addressRequired => 'Введите адрес';

  @override
  String get entranceComment => 'Подъезд, этаж, квартира, домофон';

  @override
  String get customLabel => 'Название';

  @override
  String get defaultAddress => 'Основной';

  @override
  String get makeDefault => 'Основной адрес';

  @override
  String get deleteAddressConfirm => 'Удалить этот адрес?';

  @override
  String get tabHome => 'Главная';

  @override
  String get tabOrders => 'Заказы';

  @override
  String get tabProfile => 'Профиль';

  @override
  String hello(String name) {
    return 'Здравствуйте, $name!';
  }

  @override
  String get helloNoName => 'Здравствуйте!';

  @override
  String get buyerHomeEmpty => 'Скоро здесь появятся предложения магазинов рядом с вами.';

  @override
  String get courierHomeEmpty => 'Здесь появятся заказы на доставку.';

  @override
  String get errNetwork => 'Нет связи с сервером. Проверьте интернет.';

  @override
  String get errInvalidPhone => 'Нужен кыргызский мобильный номер, например +996 555 123 456';

  @override
  String get errTooManyRequests => 'Слишком много запросов кода. Попробуйте позже.';

  @override
  String errTooManyRequestsWait(int seconds) {
    return 'Слишком много запросов кода. Попробуйте через $seconds с.';
  }

  @override
  String get errSmsFailed => 'Не удалось отправить SMS. Попробуйте позже.';

  @override
  String get errInvalidCode => 'Неверный код';

  @override
  String get errCodeExpired => 'Код устарел. Запросите новый.';

  @override
  String get errTooManyAttempts => 'Слишком много попыток. Запросите новый код.';

  @override
  String get errUserBlocked => 'Аккаунт заблокирован. Обратитесь в поддержку.';

  @override
  String get errAlreadyRegistered => 'Вы уже зарегистрированы. Войдите заново.';

  @override
  String get errSessionExpired => 'Сессия истекла. Войдите снова.';

  @override
  String get errInvalidEmail => 'Неверный email';

  @override
  String get errInvalidName => 'Имя слишком длинное';

  @override
  String get errInvalidAddress => 'Введите адрес (до 512 символов)';

  @override
  String get errNotFound => 'Не найдено. Возможно, уже удалено.';

  @override
  String get errUnknown => 'Что-то пошло не так. Попробуйте ещё раз.';
}
