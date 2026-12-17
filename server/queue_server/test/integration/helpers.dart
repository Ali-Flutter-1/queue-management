import 'package:queue_server/src/business/db_guards.dart';
import 'package:queue_server/src/business/demo_seed.dart';
import 'package:queue_server/src/business/phone_auth.dart';
import 'package:queue_server/src/generated/protocol.dart';
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart' as core;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

/// AuthServices is normally set up in server.dart's run().
void initAuth() {
  core.AuthServices.set(tokenManagerBuilders: [core.JwtConfigFromPasswords()]);
}

/// A session signed in as [phone] (created on first use).
Future<TestSessionBuilder> signedIn(TestSessionBuilder base, String phone) async {
  final user = await findOrCreateUser(base.build(), phone);
  return base.copyWith(
    authentication: AuthenticationOverride.authenticationInfo(user.authUserId.toString(), {}),
  );
}

Future<void> seed(TestSessionBuilder base) async {
  await ensureDbGuards(base.build());
  await seedDemoData(base.build(), walkIns: false, history: false);
}

class Demo {
  Demo(this.branch, this.haircut, this.chair1, this.chair2);
  final Branch branch;
  final Service haircut;
  final Counter chair1;
  final Counter chair2;

  static Future<Demo> load(TestSessionBuilder base) async {
    final s = base.build();
    final biz = (await Business.db.findFirstRow(s, where: (t) => t.slug.equals('fade-barbers')))!;
    final br = (await Branch.db.findFirstRow(s, where: (t) => t.businessId.equals(biz.id!)))!;
    final svc = (await Service.db.findFirstRow(s, where: (t) => t.name.equals('Haircut') & t.branchId.equals(br.id!)))!;
    final c1 = (await Counter.db.findFirstRow(s, where: (t) => t.name.equals('Chair 1') & t.branchId.equals(br.id!)))!;
    final c2 = (await Counter.db.findFirstRow(s, where: (t) => t.name.equals('Chair 2') & t.branchId.equals(br.id!)))!;
    return Demo(br, svc, c1, c2);
  }
}

Matcher failsWith(String code) => throwsA(isA<AppException>().having((e) => e.code, 'code', code));
