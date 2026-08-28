# frozen_string_literal: true

module SalesTaxes
  # The outcome of pricing a basket: one line per item, plus the totals.
  class Receipt
    attr_reader :lines

    def initialize(lines)
      @lines = lines.dup.freeze
      freeze
    end

    def sales_taxes
      lines.sum(Money.zero, &:taxes)
    end

    def total
      lines.sum(Money.zero, &:total)
    end
  end
end
