# Changelog

All notable changes to this project are documented in this file. The format is
based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this
project adheres to [Semantic Versioning](https://semver.org/).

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
