# frozen_string_literal: true

module SalesTaxes
  module TaxRules
    # 5% on every imported product, with no exemptions.
    class ImportDuty < TaxRule
      RATE = Rational(5, 100)

      def initialize(rounding: DEFAULT_ROUNDING)
        super(rate: RATE, rounding: rounding)
      end

      def applies_to?(product)
        product.imported?
      end
    end
  end
end
