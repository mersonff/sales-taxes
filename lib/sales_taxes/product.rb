# frozen_string_literal: true

module SalesTaxes
  # A purchasable good: the name printed on the receipt, its shelf price
  # (taxes excluded), its tax category and whether it was imported.
  class Product
    CATEGORIES = %i[book food medical other].freeze
    DEFAULT_CATEGORY = :other

    attr_reader :name, :price, :category

    def initialize(name:, price:, category: DEFAULT_CATEGORY, imported: false)
      raise ArgumentError, "unknown category: #{category.inspect}" unless CATEGORIES.include?(category)

      @name = name
      @price = price
      @category = category
      @imported = imported
      freeze
    end

    def imported?
      @imported
    end
  end
end
