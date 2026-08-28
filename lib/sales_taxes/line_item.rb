# frozen_string_literal: true

module SalesTaxes
  # A quantity of a single product inside a shopping basket.
  class LineItem
    attr_reader :quantity, :product

    def initialize(quantity:, product:)
      raise ArgumentError, "quantity must be a positive Integer, got #{quantity.inspect}" unless positive?(quantity)

      @quantity = quantity
      @product = product
      freeze
    end

    def unit_price
      product.price
    end

    private

    def positive?(quantity)
      quantity.is_a?(Integer) && quantity.positive?
    end
  end
end
