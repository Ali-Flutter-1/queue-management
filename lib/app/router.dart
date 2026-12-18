import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/session.dart';
import '../core/domain/roles.dart';
import '../features/support/presentation/legal_screen.dart';
import '../features/support/presentation/help_screen.dart';
import '../features/discovery/presentation/saved_places_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/beds/presentation/bed_board_screen.dart';
import '../features/booking/presentation/booking_screen.dart';
import '../features/booking/presentation/ticket_screen.dart';
import '../features/business_setup/presentation/business_setup_screen.dart';
import '../features/business_setup/presentation/register_business_screen.dart';
import '../features/auth/presentation/session_controller.dart';
import '../features/discovery/presentation/branch_screen.dart';
import '../features/discovery/presentation/discovery_screen.dart';
import '../features/display/presentation/display_screen.dart';
import '../features/platform_admin/presentation/platform_admin_screen.dart';
import '../features/public_web/presentation/guest_ticket_screen.dart';
import '../features/public_web/presentation/public_business_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/staff_console/presentation/staff_console_screen.dart';
import 'routes.dart';
import 'startup_screen.dart';

export 'routes.dart';

/// Where a signed-in user lands.
String homeFor(Session s) => s.isPlatformAdmin
    ? Routes.admin
    : s.isStaff
    ? Routes.staff
    : Routes.customer;

/// Role guard. Returns a redirect path or `null` to allow.
///
/// [location] is the full location (path + query). A signed-out user who
/// opens a deep link (e.g. a shared ticket or branch link) goes to
/// `/login?from=<link>` and lands back on it after signing in, if their role
/// may open it.
@visibleForTesting
String? redirectFor({required AsyncValue<Session?> session, required String location}) {
  final uri = Uri.parse(location);
  final path = uri.path;
  // Waiting-room screens (FR-17), public business pages (FR-26) and guest
  // tickets (FR-25) work signed out; signed-in users may open them too.
  if (path.startsWith(Routes.displayPrefix) ||
      path.startsWith('${Routes.publicPrefix}/') ||
      path.startsWith('${Routes.guestTicketPrefix}/') ||
      path.startsWith('${Routes.legalPrefix}/')) {
    return null;
  }
  final entry = path == Routes.splash || path == Routes.login;
  // The page to return to after the start screen / sign-in.
  final pending = entry ? uri.queryParameters['from'] : (_isHome(path) ? null : location);
  String keepFrom(String target) =>
      pending == null ? target : Uri(path: target, queryParameters: {'from': pending}).toString();

  // Couldn't load the session yet (or offline at launch): stay on the start
  // screen with Try again rather than signing the user out (ADR-046).
  if (!session.hasValue && (session.isLoading || session.hasError)) {
    return path == Routes.splash ? null : keepFrom(Routes.splash);
  }
  final s = session.value;
  if (s == null) return path == Routes.login ? null : keepFrom(Routes.login);
  if (entry) {
    final back = pending;
    if (back != null && _isSafeReturn(back) && redirectFor(session: session, location: back) == null) return back;
    return homeFor(s);
  }
  // Setup and reports are per business: admin of *that* business only.
  final admin = RegExp('^${Routes.staff}/(setup|reports)/([^/?]+)').firstMatch(path);
  if (admin != null &&
      !s.memberships.any((m) => m.businessId == admin.group(2) && m.role == StaffRole.businessAdmin)) {
    return homeFor(s);
  }
  if (path.startsWith(Routes.staff) && !s.isStaff) return homeFor(s);
  if (path.startsWith(Routes.admin) && !s.isPlatformAdmin) return homeFor(s);
  return null;
}

bool _isHome(String path) => path == Routes.customer || path == Routes.staff || path == Routes.admin;

/// Only in-app paths: no other sites, no loops back to the start or login.
bool _isSafeReturn(String from) {
  if (!from.startsWith('/') || from.startsWith('//') || from.contains('://') || from.contains(r'\')) return false;
  final path = Uri.tryParse(from)?.path;
  return path != null && path != Routes.splash && path != Routes.login;
}

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever the session changes, without rebuilding the router.
  final refresh = ValueNotifier(0);
  ref.listen(sessionControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) =>
        redirectFor(session: ref.read(sessionControllerProvider), location: state.uri.toString()),
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, _) => const StartupScreen(),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: Routes.terms,
        builder: (_, s) => LegalScreen(doc: LegalDoc.terms, from: s.uri.queryParameters['from']),
      ),
      GoRoute(
        path: Routes.privacy,
        builder: (_, s) => LegalScreen(doc: LegalDoc.privacy, from: s.uri.queryParameters['from']),
      ),
      GoRoute(
        path: Routes.customer,
        builder: (_, _) => const DiscoveryScreen(),
        routes: [
          GoRoute(
            path: 'branch/:branchId',
            builder: (_, state) => BranchScreen(branchId: state.pathParameters['branchId']!),
            routes: [
              GoRoute(
                path: 'book/:serviceId',
                builder: (_, state) => BookingScreen(
                  branchId: state.pathParameters['branchId']!,
                  serviceId: state.pathParameters['serviceId']!,
                ),
              ),
            ],
          ),
          GoRoute(path: 'register', builder: (_, _) => const RegisterBusinessScreen()),
          GoRoute(path: 'profile', builder: (_, _) => const ProfileScreen()),
          GoRoute(path: 'saved', builder: (_, _) => const SavedPlacesScreen()),
          GoRoute(path: 'help', builder: (_, _) => const HelpScreen()),
          GoRoute(
            path: 'ticket/:ticketId',
            builder: (_, state) => TicketScreen(ticketId: state.pathParameters['ticketId']!),
            routes: [
              GoRoute(
                path: 'reschedule',
                // A hand-typed or truncated link without ?branch=&service= goes
                // back to the ticket instead of crashing.
                redirect: (_, state) => state.uri.queryParameters['branch'] == null ||
                        state.uri.queryParameters['service'] == null
                    ? Routes.ticket(state.pathParameters['ticketId']!)
                    : null,
                builder: (_, state) => BookingScreen(
                  branchId: state.uri.queryParameters['branch']!,
                  serviceId: state.uri.queryParameters['service']!,
                  rescheduleTicketId: state.pathParameters['ticketId'],
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: Routes.staff, builder: (_, _) => const StaffConsoleScreen()),
      // Same URLs as before, but top-level: a nested route would keep a hidden
      // (and paused, so stale) console underneath these pages.
      GoRoute(
        path: '${Routes.staff}/setup/:businessId',
        builder: (_, state) => BusinessSetupScreen(businessId: state.pathParameters['businessId']!),
      ),
      GoRoute(
        path: '${Routes.staff}/beds/:businessId',
        builder: (_, state) => BedBoardScreen(businessId: state.pathParameters['businessId']!),
      ),
      GoRoute(
        path: '${Routes.staff}/reports/:businessId',
        builder: (_, state) => ReportsScreen(businessId: state.pathParameters['businessId']!),
      ),
      GoRoute(path: Routes.admin, builder: (_, _) => const PlatformAdminScreen()),
      GoRoute(
        path: '${Routes.publicPrefix}/:slug',
        builder: (_, state) => PublicBusinessScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: '${Routes.guestTicketPrefix}/:ticketId',
        builder: (_, state) =>
            GuestTicketScreen(ticketId: state.pathParameters['ticketId']!, token: state.uri.queryParameters['k'] ?? ''),
      ),
      GoRoute(
        path: '${Routes.displayPrefix}/:branchId',
        builder: (_, state) =>
            DisplayScreen(branchId: state.pathParameters['branchId']!, token: state.uri.queryParameters['t'] ?? ''),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
