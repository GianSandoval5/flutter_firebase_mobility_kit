enum AppUserRole { driver, passenger }

class AppUser {
  const AppUser({
    required this.id,
    required this.displayName,
    required this.role,
  });

  final String id;
  final String displayName;
  final AppUserRole role;
}

extension AppUserRoleLabel on AppUserRole {
  String get label {
    return switch (this) {
      AppUserRole.driver => 'Driver',
      AppUserRole.passenger => 'Passenger',
    };
  }
}
