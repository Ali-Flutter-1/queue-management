import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/eta.dart';
import 'package:queue/core/domain/queue_rules.dart';

const _cut = 'cut', _beard = 'beard';
Duration _dur(String s) => s == _cut ? const Duration(minutes: 20) : const Duration(minutes: 10);

Duration? _wait(List<EtaCounter> counters, List<EtaTicket> ahead, EtaTicket target) =>
    simulateWait(counters: counters, lineAhead: ahead, target: target, durationOf: _dur);

void main() {
  const cut = EtaTicket(serviceId: _cut), beard = EtaTicket(serviceId: _beard);
  final both = {_cut, _beard};

  test('one counter: sum of the services ahead (not a flat average)', () {
    final w = _wait([EtaCounter(id: 'a', serviceIds: both)], [cut, beard, beard], cut);
    expect(w, const Duration(minutes: 40));
  });

  test('two counters work in parallel', () {
    final w = _wait([EtaCounter(id: 'a', serviceIds: both), EtaCounter(id: 'b', serviceIds: both)],
        [cut, cut, cut], cut);
    // a: 0→20→40, b: 0→20 ; target starts when b is free at 20? a gets #1 (0-20), b #2 (0-20),
    // a #3 (20-40), target → b at 20.
    expect(w, const Duration(minutes: 20));
  });

  test('current customer: counter busy for the remaining time', () {
    final w = _wait([EtaCounter(id: 'a', serviceIds: both, busyFor: const Duration(minutes: 7))], [], cut);
    expect(w, const Duration(minutes: 7));
  });

  test('counters that do not offer the service are ignored', () {
    final w = _wait([
      EtaCounter(id: 'a', serviceIds: {_beard}),
      EtaCounter(id: 'b', serviceIds: {_cut}, busyFor: const Duration(minutes: 5)),
    ], [cut], cut);
    expect(w, const Duration(minutes: 25));
  });

  test('preferred counter: only that counter, others do not help', () {
    final counters = [EtaCounter(id: 'a', serviceIds: both), EtaCounter(id: 'b', serviceIds: both)];
    final w = _wait(counters, [cut, cut], const EtaTicket(serviceId: _cut, preferredCounterId: 'b'));
    // #1 → a (0-20), #2 → b (0-20), target must wait for b → 20.
    expect(w, const Duration(minutes: 20));
  });

  test('slower counter (speed) stretches its jobs', () {
    final w = _wait([EtaCounter(id: 'a', serviceIds: both, speed: 1.5)], [cut], cut);
    expect(w, const Duration(minutes: 30));
  });

  test('no open counter can serve → unknown', () {
    expect(_wait([EtaCounter(id: 'a', serviceIds: {_beard})], [], cut), isNull);
    expect(_wait([], [], cut), isNull);
  });

  test('range and speed helpers', () {
    expect(estimateFrom(const Duration(seconds: 30)).isNow, isTrue);
    expect(estimateFrom(const Duration(minutes: 40)), const WaitEstimate(32, 48));
    expect(counterSpeed([0.5, 0.5]), 1.0, reason: 'not enough samples');
    expect(counterSpeed(List.filled(5, 0.8)), closeTo(0.8, 1e-9));
    expect(counterSpeed(List.filled(5, 5.0)), 2.0, reason: 'clamped');
  });
}
