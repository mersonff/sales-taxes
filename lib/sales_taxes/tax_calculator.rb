# frozen_string_literal: true

module SalesTaxes
  # Applies every configured tax rule to a product and sums what is due.
  #
  # Each rule is rounded on its own, as the rounding rule is stated per tax
  # rate ("for a tax rate of n%, a shelf price of p contains ...").
  class TaxCalculator
    DEFAULT_RULES = [TaxRules::BasicSalesTax.new, TaxRules::ImportDuty.new].freeze

    attr_reader :rules

    def initialize(rules: DEFAULT_RULES)
      @rules = rules.dup.freeze
      freeze
    end

    # @return [Money] the tax due on a single unit of the product
    def tax_for(product)
      rules.sum(Money.zero) { |rule| rule.tax_for(product) }
    end
  end
end
