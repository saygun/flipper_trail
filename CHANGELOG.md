# Changelog

## [Unreleased]
- Flipper adapter decorator capturing before/after state on enable/disable/add/remove/clear.
- Actor attribution via thread-local Current + Rack middleware, with a system-actor fallback.
- No-op diff suppression to collapse Flipper's internal double-writes.
- ActiveRecord and Mongoid storage backends.
- `FlipperTrail.history` query API.
- Rails install generator (migration + initializer).
