# frozen_string_literal: true

module SalesTaxes
  # Reads a basket written as "<quantity> <product name> at <shelf price>",
  # one item per line, and turns it into line items.
  class BasketParser
    LINE_FORMAT = /\A(?<quantity>[1-9]\d*)\s+(?<name>\S.*?)\s+at\s+(?<price>\d+(?:\.\d{1,2})?)\z/i

    attr_reader :classifier

    def initialize(classifier: ProductClassifier.new)
      @classifier = classifier
      freeze
    end

    # @param text [String] the whole basket; blank lines are ignored
    # @return [Array<LineItem>]
    # @raise [ParseError] when a line does not follow the expected format
    def parse(text)
      text.to_s.each_line.map(&:strip).reject(&:empty?).map { |line| parse_line(line) }
    end

    private

    def parse_line(line)
      match = LINE_FORMAT.match(line)
      raise ParseError, "cannot parse basket line: #{line.inspect}" if match.nil?

      LineItem.new(quantity: match[:quantity].to_i, product: build_product(match[:name], match[:price]))
    end

    def build_product(name, price)
      Product.new(
        name: name,
        price: Money.parse(price),
        category: classifier.category_for(name),
        imported: classifier.imported?(name)
      )
    end
  end
end
