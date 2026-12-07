import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bike_diary/ui/core/validators.dart';

void main() {
  group('Validators tests', () {
    test('email validation', () {
      expect(Validators.email(null), isNotNull);
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email('test@'), isNotNull);
      expect(Validators.email('test@domain'), isNotNull);
      expect(Validators.email('dmytro@example.com'), isNull);
      expect(Validators.email('user.name+tag@sub.domain.org'), isNull);
    });

    test('password validation', () {
      expect(Validators.password(null), isNotNull);
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('1234567'), 'Мінімум 8 символів');
      expect(Validators.password('12345678'), 'Пароль має містити хоча б одну літеру');
      expect(Validators.password('abcdefgh'), 'Пароль має містити хоча б одну цифру');
      expect(Validators.password('Password123'), isNull);
      expect(Validators.password('Пароль123'), isNull);
    });

    test('name validation', () {
      expect(Validators.name(null), isNotNull);
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('A'), 'Мінімум 2 символи');
      expect(Validators.name('Дмитро'), isNull);
    });

    test('confirmPassword validation', () {
      final pwdController = TextEditingController(text: 'Secret123');
      final validator = Validators.confirmPassword(pwdController);

      expect(validator(null), 'Підтвердіть пароль');
      expect(validator(''), 'Підтвердіть пароль');
      expect(validator('WrongPassword'), 'Паролі не збігаються');
      expect(validator('Secret123'), isNull);
    });

    test('positiveNumber validation', () {
      expect(Validators.positiveNumber(null), isNotNull);
      expect(Validators.positiveNumber(''), isNotNull);
      expect(Validators.positiveNumber('0'), 'Введіть коректне число більше 0');
      expect(Validators.positiveNumber('-5'), 'Введіть коректне число більше 0');
      expect(Validators.positiveNumber('abc'), 'Введіть коректне число більше 0');
      expect(Validators.positiveNumber('15.5'), isNull);
      expect(Validators.positiveNumber('15,5'), isNull);
    });

    test('httpsUrl validation', () {
      expect(Validators.httpsUrl(null), isNotNull);
      expect(Validators.httpsUrl(''), isNotNull);
      expect(Validators.httpsUrl('http://example.com/avatar.jpg'), isNotNull);
      expect(Validators.httpsUrl('not-a-url'), isNotNull);
      expect(Validators.httpsUrl('https://example.com/avatar.png'), isNull);
    });
  });
}

