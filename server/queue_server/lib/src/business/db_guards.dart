import 'package:serverpod/serverpod.dart';

import 'core.dart';

/// Database-level backstops for rules the code already enforces under row
/// locks (ADR-048, ARCHITECTURE.md §2). Serverpod model files can't declare
/// partial unique indexes, so they are created here, idempotently, on every
/// start (and by the test seed). If a lock is ever missed, the database
/// refuses the second row instead of silently storing it.
///
/// Each index is never stricter than the code's own check.
List<(String, String)> get dbGuards {
  final active = activeStatuses.map((s) => "'$s'").join(', ');
  return [
    // FR-12: one active ticket per signed-in customer per business.
    (
      'ticket_one_active_per_customer',
      'CREATE UNIQUE INDEX IF NOT EXISTS ticket_one_active_per_customer ON "ticket" ("businessId", "customerId") '
          'WHERE "customerId" IS NOT NULL AND "status" IN ($active)',
    ),
    // ADR-032: web guests limited by phone.
    (
      'ticket_one_active_per_guest_phone',
      'CREATE UNIQUE INDEX IF NOT EXISTS ticket_one_active_per_guest_phone ON "ticket" ("businessId", "walkInPhone") '
          "WHERE \"walkInPhone\" IS NOT NULL AND \"source\" = 'web' AND \"status\" IN ($active)",
    ),
    // FR-20: one patient per bed, one bed per patient.
    (
      'bed_allocation_one_per_bed',
      'CREATE UNIQUE INDEX IF NOT EXISTS bed_allocation_one_per_bed ON "bed_allocation" ("bedId") WHERE "endedAt" IS NULL',
    ),
    (
      'bed_allocation_one_per_ticket',
      'CREATE UNIQUE INDEX IF NOT EXISTS bed_allocation_one_per_ticket ON "bed_allocation" ("ticketId") WHERE "endedAt" IS NULL',
    ),
    // FR-21: one active waitlist entry per patient.
    (
      'bed_waitlist_one_active_per_ticket',
      'CREATE UNIQUE INDEX IF NOT EXISTS bed_waitlist_one_active_per_ticket ON "bed_waitlist_entry" ("ticketId") '
          "WHERE \"status\" IN ('waiting', 'offered')",
    ),
  ];
}

/// Creates any missing guard. A guard that can't be created (existing rows
/// already break it) is logged as an error and skipped; the code checks
/// still apply.
Future<List<String>> ensureDbGuards(Session s) async {
  final failed = <String>[];
  for (final (name, sql) in dbGuards) {
    try {
      await s.db.unsafeExecute(sql);
    } catch (e) {
      failed.add(name);
      s.log('DB guard $name not created: $e', level: LogLevel.error);
    }
  }
  return failed;
}

/// Turns a guard violation into the error the client already understands.
/// Anything else is rethrown unchanged.
Never rethrowAsAppFailure(Object e, StackTrace st) {
  if (e is DatabaseQueryException && e.code == '23505') {
    final code = switch (e.constraintName) {
      'ticket_one_active_per_customer' || 'ticket_one_active_per_guest_phone' => 'ALREADY_HAS_ACTIVE_TICKET',
      'bed_allocation_one_per_bed' => 'BED_TAKEN',
      'bed_allocation_one_per_ticket' || 'bed_waitlist_one_active_per_ticket' => 'INVALID_INPUT',
      _ => null,
    };
    if (code != null) Error.throwWithStackTrace(fail(code), st);
  }
  Error.throwWithStackTrace(e, st);
}
