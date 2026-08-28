# Changelog

All notable changes to this project are documented in this file. The format is
based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this
project adheres to [Semantic Versioning](https://semver.org/).

## [1.1.1] - 2026-08-28

### Changed

- The README shows the continuous integration status and explains where the
  suite runs.

## [1.1.0] - 2026-08-28

### Changed

- Tax rules are now composed from a `TaxRate` instead of inheriting from a
  common base class: a rule is any object that answers `#applies_to?` and
  `#tax_for`, so a new tax is a new class and no existing class changes.
- Every collaborator freezes itself and its constants, so one instance can be
  shared between threads.

### Added

- Concurrency check that prices the same basket from 16 threads sharing a
  single parser, pricer and formatter.
- Continuous integration running the suite on GitHub Actions, and a default
  `rake` task.
- Documentation of the design decisions and of the thread safety guarantees.

## [1.0.0] - 2026-08-27

### Added

- Printing of shopping basket receipts, read from files or from standard input.
- Basic sales tax of 10%, exempting books, food and medical products.
- Import duty of 5% on imported goods, with no exemptions.
- Taxes rounded up to the nearest 0.05 and charged per unit.
- Monetary amounts handled as integer cents, so totals never suffer from
  floating point errors.
- RSpec suite with 100% line and branch coverage, including the three sample
  baskets of the challenge.
