import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/router.dart';
import 'package:queue/core/auth/session.dart';
import 'package:queue/core/domain/roles.dart';

const _customer = Session(userId: 'c', phone: '1');
const _staff = Session(
  userId: 's',
  phone: '2',
  memberships: [Membership(businessId: 'b', role: StaffRole.staff)],
);
const _admin = Session(userId: 'a', phone: '3', isPlatformAdmin: true);

String? _go(Session? s, String location) =>
    redirectFor(session: AsyncData(s), location: location);

void main() {
  test('signed out always goes to login', () {
    expect(_go(null, Routes.customer), Routes.login);
    expect(_go(null, Routes.staff), Routes.login);
    expect(_go(null, Routes.login), isNull);
  });

  test('signed-in users land on their home', () {
    expect(_go(_customer, Routes.login), Routes.customer);
    expect(_go(_staff, Routes.login), Routes.staff);
    expect(_go(_admin, Routes.splash), Routes.admin);
  });

  test('role guards', () {
    expect(_go(_customer, Routes.staff), Routes.customer);
    expect(_go(_customer, Routes.admin), Routes.customer);
    expect(_go(_staff, Routes.admin), Routes.staff);
    expect(_go(_staff, Routes.customer), isNull, reason: 'staff are customers too');
  });

  test('deep links survive sign-in', () {
    const link = '/home/ticket/t1';
    final login = _go(null, link)!;
    expect(Uri.parse(login).path, Routes.login);
    expect(Uri.parse(login).queryParameters['from'], link);
    expect(_go(_customer, login), link);
    // A link the role can't open goes home instead.
    expect(_go(_customer, '/login?from=${Uri.encodeComponent(Routes.admin)}'), Routes.customer);
    // Only in-app paths.
    expect(_go(_customer, '/login?from=${Uri.encodeComponent('//evil.example')}'), Routes.customer);
    expect(_go(_customer, '/login?from=${Uri.encodeComponent('https://evil.example')}'), Routes.customer);
    // Through the start screen while the session loads.
    final splash = redirectFor(session: const AsyncLoading(), location: link)!;
    expect(Uri.parse(splash).queryParameters['from'], link);
    expect(_go(_customer, splash), link);
    expect(_go(null, splash), login);
  });

  test('setup and reports need admin of that business', () {
    const owner = Session(
      userId: 'o',
      phone: '4',
      memberships: [
        Membership(businessId: 'b1', role: StaffRole.businessAdmin),
        Membership(businessId: 'b2', role: StaffRole.staff),
      ],
    );
    expect(_go(owner, '/staff/setup/b1'), isNull);
    expect(_go(owner, '/staff/reports/b1'), isNull);
    expect(_go(owner, '/staff/setup/b2'), Routes.staff);
    expect(_go(owner, '/staff/reports/b3'), Routes.staff);
  });

  test('while loading, stay on splash', () {
    expect(redirectFor(session: const AsyncLoading(), location: Routes.customer), Routes.splash);
  });
}
