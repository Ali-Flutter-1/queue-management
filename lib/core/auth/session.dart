import '../domain/roles.dart';

/// The signed-in user. Every user is a customer; [memberships] add staff roles.
class Session {
  const Session({
    required this.userId,
    required this.phone,
    this.name,
    this.memberships = const [],
    this.isPlatformAdmin = false,
  });

  final String userId;
  final String phone;
  final String? name;
  final List<Membership> memberships;
  final bool isPlatformAdmin;

  bool get isStaff => memberships.isNotEmpty;

  Membership? membershipFor(String businessId) {
    for (final m in memberships) {
      if (m.businessId == businessId) return m;
    }
    return null;
  }
}
