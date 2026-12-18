import 'dart:async';
import 'dart:io' show stderr;

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart' show JwtConfigFromPasswords, AuthServicesInit;

import 'src/business/branch_ctx.dart';
import 'src/business/core.dart' show isDemoMode;
import 'src/business/db_guards.dart';
import 'src/business/demo_seed.dart';
import 'src/generated/endpoints.dart';
import 'src/generated/protocol.dart';

/// Starts the Queue server (ADR-042).
void run(List<String> args) async {
  final pod = Serverpod(args, Protocol(), Endpoints());

  // Phone sign-in issues Serverpod JWTs (access + refresh).
  pod.initializeAuthServices(tokenManagerBuilders: [JwtConfigFromPasswords()]);

  await pod.start();

  // ADR-048: partial unique indexes Serverpod models can't declare.
  final guardSession = await pod.createSession();
  try {
    await ensureDbGuards(guardSession);
  } finally {
    await guardSession.close();
  }

  if (isDemoMode) {
    stderr.writeln('QUEUE_DEMO_MODE is on: sign-in code is always 123456. Demo only, no real customers.');
  }
  if (pod.runMode == ServerpodRunMode.development || isDemoMode) {
    final session = await pod.createSession();
    try {
      await seedDemoData(session);
    } finally {
      await session.close();
    }
  }

  // Timed rules (FR-16 no-shows, appointment activation, holds, "delayed"
  // messages). Single server for now; with several, move to a FutureCall
  // so only one runs it.
  var running = false;
  Timer.periodic(const Duration(seconds: 30), (_) async {
    if (running) return;
    running = true;
    final session = await pod.createSession(enableLogging: false);
    try {
      await runTimedJobs(session);
    } catch (e, st) {
      session.log('timed jobs failed: $e', level: LogLevel.error, stackTrace: st);
    } finally {
      await session.close();
      running = false;
    }
  });
}
