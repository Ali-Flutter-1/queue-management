# queue_domain

Entities and rules (queue order, wait estimates, schedules, messages, beds)
used by both the Flutter app (`package:queue/core/domain/*` re-exports these)
and the server in `server/queue_server`. Pure Dart: no Flutter imports.
The tests that act as the spec live in the app's `test/core/domain/`.
