# Sales Taxes

[![CI](https://github.com/mersonff/sales-taxes/actions/workflows/ci.yml/badge.svg)](https://github.com/mersonff/sales-taxes/actions/workflows/ci.yml)

Prints the receipt of a shopping basket: every item with its price including
taxes, the total amount of sales taxes and the total cost of the basket.

Two taxes apply:

- **Basic sales tax**: 10% on all goods, except books, food and medical products.
- **Import duty**: 5% on all imported goods, with no exemptions.

Each tax is rounded up to the nearest 0.05.

## Requirements

Ruby 3.1 or newer (developed and tested on 3.3.10). The application itself uses
only the Ruby standard library; RSpec, SimpleCov and Rake are development
dependencies, used for testing only.

## Running the application

A basket is a text file with one item per line, in the format
`<quantity> <product name> at <shelf price>`:

```
2 book at 12.49
1 music CD at 14.99
1 chocolate bar at 0.85
```

Print the receipt of one or more baskets:

```bash
./bin/receipt data/input_1.txt
./bin/receipt data/input_1.txt data/input_2.txt data/input_3.txt
```

Or read a basket from standard input:

```bash
./bin/receipt < data/input_2.txt
cat data/input_3.txt | ./bin/receipt
```

Output for `data/input_3.txt`:

```
1 imported bottle of perfume: 32.19
1 bottle of perfume: 20.89
1 packet of headache pills: 9.75
3 imported boxes of chocolates: 35.55
Sales Taxes: 7.90
Total: 98.38
```

The three baskets of the challenge are in `data/`. Invalid input is reported on
standard error and the process exits with status `1`.

## Running the tests

```bash
bundle install
bundle exec rspec     # or: bundle exec rake
```

The suite runs the three sample baskets end to end (`spec/acceptance`) and every
class in isolation. SimpleCov enforces **100% line and branch coverage**, so the
suite fails if any code goes untested, and writes a report to
`coverage/index.html`. The same suite runs on GitHub Actions for every push to
`main` and `develop`.

## How the code is organised

Each object has one job, and the pipeline reads in the same order as the
problem statement:

```
text  ─►  BasketParser  ─►  BasketPricer  ─►  Receipt  ─►  ReceiptFormatter  ─►  text
                │                │
       ProductClassifier    TaxCalculator ─► TaxRules::BasicSalesTax ─► TaxRate
                                          └► TaxRules::ImportDuty    ─► TaxRate
```

| Object | Responsibility |
| --- | --- |
| `Money` | An exact amount, stored as integer cents |
| `TaxRate` | A percentage plus the rounding it requires (`np/100` rounded up to 0.05) |
| `TaxRules::BasicSalesTax` | Knows the 10% rate and which categories are exempt |
| `TaxRules::ImportDuty` | Knows the 5% rate and that imported goods have no exemptions |
| `TaxCalculator` | Sums the taxes every rule charges on a product |
| `Product` | Name, shelf price, tax category, import status |
| `ProductClassifier` | Infers category and import status from the product name |
| `LineItem` | A quantity of a product in the basket |
| `ReceiptLine` / `Receipt` | The priced basket and its totals |
| `BasketPricer` | Turns basket lines into a receipt |
| `BasketParser` | Reads baskets written as text |
| `ReceiptFormatter` | Renders the receipt |
| `CLI` | Reads the input, prints the receipts, reports errors |

## Design decisions

**Composition, not inheritance.** The tax rules share no superclass. Each one is
a small object that owns its own rule and *has a* `TaxRate`, and `TaxCalculator`
*has a* collection of rules. They only share the two messages the calculator
sends them, `#applies_to?` and `#tax_for`, so a rule is anything that answers
those — plain Ruby duck typing. Adding a new tax means adding one class and
passing it in; no existing class changes:

```ruby
class LuxuryTax
  RATE = SalesTaxes::TaxRate.new(percentage: 20)
  THRESHOLD = SalesTaxes::Money.parse('100.00')

  def applies_to?(product) = product.price > THRESHOLD
  def tax_for(product) = applies_to?(product) ? RATE.on(product.price) : SalesTaxes::Money.zero
end

calculator = SalesTaxes::TaxCalculator.new(
  rules: SalesTaxes::TaxCalculator::DEFAULT_RULES + [LuxuryTax.new]
)
SalesTaxes::BasketPricer.new(tax_calculator: calculator).price(line_items)
```

**Calculating, totalling and printing are separate objects.** `TaxCalculator`
never formats and `ReceiptFormatter` never calculates, so changing the receipt
layout cannot break the arithmetic. `CLI` only wires input and output together.

**Every collaborator is injected, with a sensible default.** `BasketPricer.new`
works out of the box, while `BasketPricer.new(tax_calculator: ...)` swaps the
tax policy. That is what makes each class testable in isolation.

**No floating point.** `Money` holds integer cents and taxes are computed with
`Rational`, so three items at 11.25 or a 5% duty on 27.99 can never drift by a
cent. Amounts become text only when they are printed.

**Errors belong to the domain.** Bad input raises `SalesTaxes::ParseError`,
which the CLI turns into a message on standard error and a non-zero exit status
instead of a stack trace.

## Thread safety

Every object in `lib/` is immutable: value objects (`Money`, `Product`,
`LineItem`, `Receipt`, ...) and collaborators (`TaxRate`, the tax rules,
`TaxCalculator`, `BasketParser`, `BasketPricer`, `ReceiptFormatter`) freeze
themselves in their constructor, and their constants are frozen too. Nothing
keeps per-call state in an instance variable and nothing is memoised, so one
instance of each collaborator can be shared between threads — a long running
process can build them once at boot.
`spec/acceptance/thread_safety_spec.rb` prices the same basket from 16 threads
sharing a single parser, pricer and formatter, and checks that every thread gets
the same receipt.

## Assumptions

1. **Tax categories are inferred from the product name.** There is no product
   catalogue in the input, so `ProductClassifier` matches whole words against a
   small keyword list (`book`, `chocolate`, `pills`, ...). Anything unknown is
   treated as taxable, which is the safe default. In a real system this metadata
   would come from the catalogue, which is why classification lives in one class
   that can be replaced without touching the tax rules.
2. **A product is imported when its name contains the word `imported`.**
3. **Taxes are calculated per unit and then multiplied by the quantity.** This is
   what the expected output requires: 3 imported boxes of chocolates at 11.25 are
   taxed 0.60 each, giving 35.55.
4. **Each tax rate is rounded separately**, since the rounding rule is stated per
   tax rate ("for a tax rate of n%, a shelf price of p contains ..."). The sample
   data does not distinguish this from rounding a combined 15% rate, so the
   literal reading of the statement was kept.
5. **The shelf price in the input excludes taxes**, and prices are positive
   amounts with at most two decimal places.
6. **The product name is printed exactly as it was entered**, including the word
   `imported`.
7. **Quantities are positive integers.** A line such as `0 book at 12.49` is
   rejected as invalid input.
