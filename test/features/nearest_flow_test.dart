import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/domain/geo.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';
import 'package:queue/core/location/location_service.dart';

class _FixedLocation implements LocationService {
  _FixedLocation(this.point);
  final GeoPoint? point;
  int asked = 0;

  @override
  Future<GeoPoint?> current() async {
    asked++;
    return point;
  }
}

Future<void> _start(WidgetTester tester, LocationService location) async {
  tester.view.physicalSize = const Size(900, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final backend = FakeBackend();
  addTearDown(backend.dispose);
  await tester.pumpWidget(ProviderScope(
    retry: appRetry,
    overrides: [
      fakeBackendProvider.overrideWithValue(backend),
      locationServiceProvider.overrideWithValue(location),
    ],
    child: const QueueApp(),
  ));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.phone')), '03001234567');
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('FR-28: "Nearest" asks for location only on tap, sorts and shows km', (tester) async {
    final location = _FixedLocation(const GeoPoint(31.47, 74.27)); // near the hospital
    await _start(tester, location);
    expect(location.asked, 0, reason: 'no location request until the customer asks');
    expect(find.byKey(const Key('home.distance.${FakeBackend.demoBranchId}')), findsNothing);

    await tester.tap(find.byKey(const Key('home.sortByDistance')));
    await tester.pumpAndSettle();
    expect(location.asked, 1);
    double y(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(y('Green Valley Hospital'), lessThan(y('City Clinic')));
    expect(y('City Clinic'), lessThan(y('Fade Barbers')));
    expect(find.byKey(const Key('home.distance.${FakeBackend.hospitalBranchId}')), findsOneWidget);
    expect(find.textContaining(' km'), findsNWidgets(3));

    // Tapping again turns it off and drops the location.
    await tester.tap(find.byKey(const Key('home.sortByDistance')));
    await tester.pumpAndSettle();
    expect(find.textContaining(' km'), findsNothing);
  });

  testWidgets('FR-28: location denied → explains, stays unsorted', (tester) async {
    await _start(tester, _FixedLocation(null));
    await tester.tap(find.byKey(const Key('home.sortByDistance')));
    await tester.pumpAndSettle();
    expect(find.text('Turn on location to sort by distance.'), findsOneWidget);
    expect(find.textContaining(' km'), findsNothing);
  });
}
