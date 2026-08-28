# frozen_string_literal: true

RSpec.describe SalesTaxes::BasketParser do
  subject(:parser) { described_class.new }

  describe '#parse' do
    it 'reads the quantity, the name and the shelf price of every line' do
      line_item = parser.parse('2 book at 12.49').first

      expect(line_item).to have_attributes(quantity: 2)
      expect(line_item.product).to have_attributes(name: 'book', price: money('12.49'))
    end

    it 'reads one line item per line' do
      basket = "1 music CD at 14.99\n1 chocolate bar at 0.85\n"

      expect(parser.parse(basket).map { |item| item.product.name })
        .to eq(['music CD', 'chocolate bar'])
    end

    it 'classifies the product' do
      product = parser.parse('1 packet of headache pills at 9.75').first.product

      expect(product.category).to eq(:medical)
    end

    it 'flags imported products' do
      product = parser.parse('1 imported bottle of perfume at 27.99').first.product

      expect(product).to be_imported
    end

    it 'keeps the product name that has to be printed on the receipt' do
      product = parser.parse('3 imported boxes of chocolates at 11.25').first.product

      expect(product.name).to eq('imported boxes of chocolates')
    end

    it 'ignores blank lines and surrounding whitespace' do
      expect(parser.parse("\n  2 book at 12.49  \n\n").size).to eq(1)
    end

    it 'returns nothing for an empty basket' do
      expect(parser.parse('')).to be_empty
    end

    it 'accepts a name that contains the word "at"' do
      product = parser.parse('1 bottle of imported water at 2.00').first.product

      expect(product.name).to eq('bottle of imported water')
    end

    it 'uses the injected classifier' do
      classifier = instance_double(SalesTaxes::ProductClassifier, category_for: :book, imported?: false)
      product = described_class.new(classifier: classifier).parse('1 music CD at 14.99').first.product

      expect(product.category).to eq(:book)
    end

    [
      'book at 12.49',
      '2 book 12.49',
      '2 at 12.49',
      '0 book at 12.49',
      '2 book at twelve'
    ].each do |line|
      it "rejects #{line.inspect}" do
        expect { parser.parse(line) }
          .to raise_error(SalesTaxes::ParseError, /cannot parse basket line/)
      end
    end
  end
end
