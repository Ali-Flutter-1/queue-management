import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Device "now" for UI labels (Today/Tomorrow, day lists). Server decisions
/// never use it. Tests override it to match the fake backend clock.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);
