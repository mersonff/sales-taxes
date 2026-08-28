# frozen_string_literal: true

module SalesTaxes
  module TaxRules
    # 10% on everything except books, food and medical products.
    class BasicSalesTax < TaxRule
      RATE = Rational(10, 100)
      EXEMPT_CATEGORIES = %i[book food medical].freeze

      def initialize(rounding: DEFAULT_ROUNDING)
        super(rate: RATE, rounding: rounding)
      end

      def applies_to?(product)
        !EXEMPT_CATEGORIES.include?(product.category)
      end
    end
  end
end
