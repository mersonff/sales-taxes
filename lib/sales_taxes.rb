# frozen_string_literal: true

# Sales tax calculation for shopping baskets.
module SalesTaxes
  VERSION = '1.0.0'
end

require_relative 'sales_taxes/errors'
require_relative 'sales_taxes/money'
require_relative 'sales_taxes/nearest_increment_rounding'
require_relative 'sales_taxes/product'
require_relative 'sales_taxes/product_classifier'
require_relative 'sales_taxes/line_item'
require_relative 'sales_taxes/tax_rules/tax_rule'
require_relative 'sales_taxes/tax_rules/basic_sales_tax'
require_relative 'sales_taxes/tax_rules/import_duty'
require_relative 'sales_taxes/tax_calculator'
require_relative 'sales_taxes/receipt_line'
require_relative 'sales_taxes/receipt'
require_relative 'sales_taxes/basket_pricer'
require_relative 'sales_taxes/basket_parser'
require_relative 'sales_taxes/receipt_formatter'
require_relative 'sales_taxes/cli'
