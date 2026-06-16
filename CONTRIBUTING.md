# Contributing to flipper_trail

Thanks for your interest in improving flipper_trail! This document covers how to
get set up locally, run the test suite, and what we expect in a pull request.

By participating in this project you agree to abide by our
[Code of Conduct](CODE_OF_CONDUCT.md).

## Local setup

The gem installs its dependencies into `vendor/bundle` (configured via
`.bundle/config`). After cloning, install everything with:

```bash
bin/setup        # wraps `bundle install`
# or directly:
bundle install
```

## Running the suite

The specs run against two storage backends:

```bash
bundle exec rspec              # 45 examples — ActiveRecord on an in-memory SQLite database
MONGOID=1 bundle exec rspec    # 50 examples — adds the Mongoid backend
```

The Mongoid run requires a running `mongod` reachable at `127.0.0.1:27017`. The
default (SQLite) run has no external service dependency.

## Linting

```bash
bundle exec rubocop
```

RuboCop must report **zero** offenses. The configuration lives in `.rubocop.yml`.

## The full gate

`bundle exec rake` runs both the spec suite and RuboCop, and is the single
command CI mirrors. Run it before opening a pull request:

```bash
bundle exec rake
```

## Backends are optional, host-provided

ActiveRecord (`activerecord`) and Mongoid (`mongoid`) are **optional** storage
backends. They are declared as development dependencies so the suite can exercise
both, but they are **not** runtime dependencies of the gem — your application
provides whichever ORM it already uses. The only runtime dependencies are
`activesupport` and `flipper`.

## Pull request expectations

- **Add tests** covering your change; keep `bundle exec rspec` and
  `MONGOID=1 bundle exec rspec` green.
- **Update the [CHANGELOG](CHANGELOG.md)** under the `## [Unreleased]` heading.
- **Keep RuboCop clean** — no new offenses (`bundle exec rubocop`).
- Make sure `bundle exec rake` passes locally before pushing.

Thanks again for contributing!
