/// Route paths. Screens import this file, not router.dart.
abstract final class Routes {
  static const splash = '/';
  static const login = '/login';
  static const customer = '/home';
  static const staff = '/staff';
  static const admin = '/admin';

  static String branch(String branchId) => '$customer/branch/$branchId';
  static String ticket(String ticketId) => '$customer/ticket/$ticketId';
  static String book(String branchId, String serviceId) => '${branch(branchId)}/book/$serviceId';
  static String reschedule(String ticketId, String branchId, String serviceId) =>
      '${ticket(ticketId)}/reschedule?branch=$branchId&service=$serviceId';
  static const registerBusiness = '$customer/register';
  static String setup(String businessId) => '$staff/setup/$businessId';
  static String reports(String businessId) => '$staff/reports/$businessId';
  static String beds(String businessId) => '$staff/beds/$businessId';

  /// Waiting-room screen (FR-17). No sign-in; authorised by the display token.
  static const displayPrefix = '/display';
  static String display(String branchId, String token) => '$displayPrefix/$branchId?t=$token';
}
