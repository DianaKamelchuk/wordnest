class Validators {
  static String? required(String? v, [String field = 'Поле']) {
    if (v == null || v.trim().isEmpty) return '$field обов\'язкове';
    return null;
  }

  static String? email(String? v) {
    final r = required(v, 'Email');
    if (r != null) return r;
    final ok = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(v!.trim());
    return ok ? null : 'Введіть коректний email';
  }

  static String? password(String? v) {
    final r = required(v, 'Пароль');
    if (r != null) return r;
    if (v!.length < 7) return 'Пароль має містити щонайменше 7 символів';
    return null;
  }
}