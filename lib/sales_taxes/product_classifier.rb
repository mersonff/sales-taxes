# frozen_string_literal: true

module SalesTaxes
  # Infers the tax category and the import status of a product from the name
  # written on the basket line.
  #
  # Keyword matching is a deliberate simplification: a production system would
  # read this metadata from a product catalogue instead of guessing it.
  class ProductClassifier
    KEYWORDS = {
      book: %w[book books].freeze,
      food: %w[
        bread cake candy cheese chocolate chocolates coffee cookie cookies
        food fruit milk rice snack snacks sweets tea
      ].freeze,
      medical: %w[
        aspirin bandage medicine ointment paracetamol pill pills prescription
        syrup vitamin vitamins
      ].freeze
    }.freeze

    IMPORTED_KEYWORD = 'imported'

    def initialize
      freeze
    end

    # @return [Symbol] one of Product::CATEGORIES
    def category_for(name)
      words = words_in(name)
      category, = KEYWORDS.find { |_category, keywords| words.intersect?(keywords) }
      category || Product::DEFAULT_CATEGORY
    end

    def imported?(name)
      words_in(name).include?(IMPORTED_KEYWORD)
    end

    private

    def words_in(name)
      name.to_s.downcase.scan(/[a-z]+/)
    end
  end
end
