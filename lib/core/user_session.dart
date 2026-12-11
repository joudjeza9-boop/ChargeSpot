class AppUser {
  final String name;
  final String email;
  final String phone;

  const AppUser({required this.name, required this.email, this.phone = ''});

  /// الاسم الأول (للترحيب بالـ Home)
  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.first.isEmpty ? name : parts.first;
  }
}

class UserSession {
  UserSession._();

  static AppUser? current;

  static void start(AppUser user) => current = user;

  static void clear() => current = null;
}
