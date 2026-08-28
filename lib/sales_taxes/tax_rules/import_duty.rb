# frozen_string_literal: true

module SalesTaxes
  module TaxRules
    # 5% on every imported good, with no exemptions.
    class ImportDuty
      PERCENTAGE = 5

      attr_reader :rate

      def initialize(rate: TaxRate.new(percentage: PERCENTAGE))
        @rate = rate
        freeze
      end

      def applies_to?(product)
        product.imported?
      end

      # @return [Money] the tax due on a single unit of the product
      def tax_for(product)
        return Money.zero unless applies_to?(product)

        rate.on(product.price)
      end
    end
  end
end
