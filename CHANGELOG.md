# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Audit store is now inferred from the wrapped Flipper adapter (`ActiveRecord` → `:active_record`, `Mongo` → `:mongoid`); `config.storage` is an optional override (previously required for non-ActiveRecord apps). Wrapping an un-inferable adapter without setting `config.storage` raises a clear error.
- Added an `actor_id`/`created_at` index to both storage backends (the `history(actor_id:)` filter was previously unindexed). Documented that Mongoid audit indexes must be built once via `create_indexes` (declaration does not auto-create them).

### Added

- Flipper adapter decorator capturing before/after state on enable/disable/add/remove/clear.
- Actor attribution via thread-local Current + Rack middleware, with a system-actor fallback.
- No-op diff suppression to collapse Flipper's internal double-writes.
- ActiveRecord and Mongoid storage backends.
- `FlipperTrail.history` query API.
- `FlipperTrail.wrap(adapter)` convenience helper for wiring the audit decorator.
- Rails install generator (migration + initializer).
