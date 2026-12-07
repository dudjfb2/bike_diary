import 'package:flutter/material.dart';

/// Collection of form field validators used throughout the application.
class Validators {
  Validators._();

  /// Email validation: required, matches standard email format.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Електронна пошта обов\'язкова';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Невірний формат електронної пошти';
    }
    return null;
  }

  /// Password validation: minimum 8 characters, must contain letters and digits.
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Пароль обов\'язковий';
    }
    if (value.length < 8) {
      return 'Мінімум 8 символів';
    }
    if (!RegExp(r'[a-zA-Zа-яА-ЯіІїЇєЄґҐ]').hasMatch(value)) {
      return 'Пароль має містити хоча б одну літеру';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Пароль має містити хоча б одну цифру';
    }
    return null;
  }

  /// Name validation: required, minimum 2 characters.
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ім\'я обов\'язкове';
    }
    if (value.trim().length < 2) {
      return 'Мінімум 2 символи';
    }
    return null;
  }

  /// Confirm password validation: checks match against original password.
  static String? Function(String?) confirmPassword(
    TextEditingController passwordController,
  ) {
    return (String? value) {
      if (value == null || value.isEmpty) {
        return 'Підтвердіть пароль';
      }
      if (value != passwordController.text) {
        return 'Паролі не збігаються';
      }
      return null;
    };
  }

  /// Generic required field validator.
  static String? required(String? value, [String fieldName = 'Поле']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName є обов\'язковим';
    }
    return null;
  }

  /// Validates a positive decimal number (e.g. distance in km).
  static String? positiveNumber(String? value, [String fieldName = 'Значення']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName обов\'язкове';
    }
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) {
      return 'Введіть коректне число більше 0';
    }
    return null;
  }

  /// Validates HTTPS image URL.
  static String? httpsUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Посилання обов\'язкове';
    }
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasScheme || uri.scheme != 'https') {
      return 'Введіть коректне HTTPS-посилання (починається з https://)';
    }
    return null;
  }
}
