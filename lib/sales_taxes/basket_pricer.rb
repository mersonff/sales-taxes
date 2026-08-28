# frozen_string_literal: true

module SalesTaxes
  # Turns the parsed basket into a receipt by charging every line item.
  class BasketPricer
    attr_reader :tax_calculator

    def initialize(tax_calculator: TaxCalculator.new)
      @tax_calculator = tax_calculator
      freeze
    end

    # @param line_items [Array<LineItem>]
    # @return [Receipt]
    def price(line_items)
      Receipt.new(line_items.map { |line_item| price_line(line_item) })
    end

    private

    def price_line(line_item)
      ReceiptLine.new(line_item: line_item, unit_tax: tax_calculator.tax_for(line_item.product))
    end
  end
end
