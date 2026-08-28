# Sales Taxes

Prints the receipt of a shopping basket: every item with its price including
taxes, the total amount of sales taxes and the total cost of the basket.

Taxes follow two rules:

- **Basic sales tax**: 10% on all goods, except books, food and medical products.
- **Import duty**: 5% on all imported goods, with no exemptions.

Each tax is rounded up to the nearest 0.05.

## Requirements

Ruby 3.1 or newer (developed on 3.3). The application itself uses only the Ruby
standard library; RSpec and SimpleCov are used for testing only.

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

The three baskets of the challenge are provided in `data/`. Invalid input is
reported on standard error and the process exits with status `1`.

## Running the tests

```bash
bundle install
bundle exec rspec
```

The suite covers the three sample baskets end to end (`spec/acceptance`) as well
as every class in isolation. SimpleCov enforces 100% line and branch coverage
and writes a report to `coverage/index.html`.

RSpec can also be run without Bundler if the gems are already installed:

```bash
rspec
```

## Project structure

```
bin/receipt                     command line entry point
data/                           the three sample baskets
lib/sales_taxes.rb              library entry point
lib/sales_taxes/
  money.rb                      monetary amounts, stored as integer cents
  nearest_increment_rounding.rb rounding up to the nearest 0.05
  product.rb                    name, shelf price, tax category, import status
  product_classifier.rb         infers category and import status from the name
  line_item.rb                  a quantity of a product in the basket
  tax_rules/                    basic sales tax and import duty
  tax_calculator.rb             sums the taxes due on a product
  basket_parser.rb              reads baskets written as text
  basket_pricer.rb              turns basket lines into a receipt
  receipt.rb, receipt_line.rb   the priced basket and its totals
  receipt_formatter.rb          renders the receipt
  cli.rb                        reads the input, prints the receipts
```

The flow is: `BasketParser` → `BasketPricer` (using `TaxCalculator` and its
`TaxRules`) → `Receipt` → `ReceiptFormatter`. Taxes are the only variable part
of the domain, so rules, rates and rounding are injected collaborators: adding a
new tax means adding a rule class, not editing the calculator.

## Assumptions

1. **Tax categories are inferred from the product name.** There is no product
   catalogue in the input, so `ProductClassifier` matches whole words against a
   small keyword list (`book`, `chocolate`, `pills`, ...). Anything unknown is
   treated as taxable, which is the safe default. In a real system this metadata
   would come from the catalogue, which is why classification is isolated in a
   single class.
2. **A product is imported when its name contains the word `imported`.**
3. **Taxes are calculated per unit and then multiplied by the quantity.** This is
   what the expected output requires: 3 imported boxes of chocolates at 11.25 are
   taxed 0.60 each, giving 35.55.
4. **Each tax rate is rounded separately**, since the rounding rule is stated per
   tax rate ("for a tax rate of n%, a shelf price of p contains ..."). The sample
   data does not distinguish this from rounding the combined rate once, so the
   literal reading of the statement was kept.
5. **The shelf price in the input excludes taxes**, and prices are positive
   amounts with at most two decimal places.
6. **The product name is printed exactly as it was entered**, including the word
   `imported`.
7. **Quantities are positive integers.** A line such as `0 book at 12.49` is
   rejected as invalid input.
8. **Amounts are handled as integer cents**, never as floats, so no rounding
   error can creep into the totals.
