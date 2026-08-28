# frozen_string_literal: true

module SalesTaxes
  module TaxRules
    # Base class for a tax charged at a fixed percentage of the shelf price.
    #
    # Subclasses only have to answer whether they apply to a given product; the
    # percentage and the rounding are handled here.
    class TaxRule
      DEFAULT_ROUNDING = NearestIncrementRounding.new(Money.new(5))

      attr_reader :rate, :rounding

      def initialize(rate:, rounding: DEFAULT_ROUNDING)
        @rate = Rational(rate)
        @rounding = rounding
        freeze
      end

      def applies_to?(_product)
        raise NotImplementedError, "#{self.class} must implement #applies_to?"
      end

      # @return [Money] the tax due on a single unit of the product
      def tax_for(product)
        return Money.zero unless applies_to?(product)

        rounding.round_up(product.price.cents * rate)
      end
    end
  end
end
