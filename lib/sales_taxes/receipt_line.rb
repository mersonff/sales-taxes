# frozen_string_literal: true

module SalesTaxes
  # A priced basket line: what was bought and the taxes charged on it.
  class ReceiptLine
    attr_reader :line_item, :unit_tax

    def initialize(line_item:, unit_tax:)
      @line_item = line_item
      @unit_tax = unit_tax
      freeze
    end

    def description
      line_item.product.name
    end

    def quantity
      line_item.quantity
    end

    # @return [Money] taxes charged for the whole line
    def taxes
      unit_tax * quantity
    end

    # @return [Money] price of the whole line, taxes included
    def total
      (line_item.unit_price + unit_tax) * quantity
    end
  end
end
