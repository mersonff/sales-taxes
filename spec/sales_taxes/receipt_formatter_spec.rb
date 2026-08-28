# frozen_string_literal: true

RSpec.describe SalesTaxes::ReceiptFormatter do
  subject(:formatter) { described_class.new }

  let(:receipt) do
    SalesTaxes::Receipt.new(
      [
        SalesTaxes::ReceiptLine.new(line_item: build_line_item(quantity: 2, name: 'book', price: '12.49'),
                                    unit_tax: SalesTaxes::Money.zero),
        SalesTaxes::ReceiptLine.new(line_item: build_line_item(name: 'music CD', price: '14.99'),
                                    unit_tax: money('1.50'))
      ]
    )
  end

  describe '#render' do
    it 'prints one line per item, then the taxes and the total' do
      expect(formatter.render(receipt)).to eq(<<~RECEIPT)
        2 book: 24.98
        1 music CD: 16.49
        Sales Taxes: 1.50
        Total: 41.47
      RECEIPT
    end

    it 'prints the totals of an empty basket' do
      expect(formatter.render(SalesTaxes::Receipt.new([]))).to eq(<<~RECEIPT)
        Sales Taxes: 0.00
        Total: 0.00
      RECEIPT
    end
  end
end
