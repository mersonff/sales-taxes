# frozen_string_literal: true

module SalesTaxes
  module TaxRules
    # 10% on all goods, except books, food and medical products.
    #
    # The rule owns the categories it exempts and composes the rate it charges;
    # it shares no superclass with the other rules, only the pair of messages
    # the TaxCalculator sends to every rule: #applies_to? and #tax_for.
    class BasicSalesTax
      PERCENTAGE = 10
      EXEMPT_CATEGORIES = %i[book food medical].freeze

      attr_reader :rate

      def initialize(rate: TaxRate.new(percentage: PERCENTAGE))
        @rate = rate
        freeze
      end

      def applies_to?(product)
        !EXEMPT_CATEGORIES.include?(product.category)
      end

      # @return [Money] the tax due on a single unit of the product
      def tax_for(product)
        return Money.zero unless applies_to?(product)

        rate.on(product.price)
      end
    end
  end
end
