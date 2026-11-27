/// Role a user holds at one business. Customer is implicit for every user.
enum StaffRole {
  businessAdmin('business_admin'),
  staff('staff');

  const StaffRole(this.wire);

  final String wire;

  static StaffRole fromWire(String value) => values.firstWhere((r) => r.wire == value);
}

/// One row of `staff_members`.
class Membership {
  const Membership({
    required this.businessId,
    required this.role,
    this.branchId,
    this.canManageBeds = false,
  });

  final String businessId;

  /// `null` means all branches of the business.
  final String? branchId;
  final StaffRole role;
  final bool canManageBeds;
}
