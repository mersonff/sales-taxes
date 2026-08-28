# frozen_string_literal: true

RSpec.describe SalesTaxes::Receipt do
  subject(:receipt) { described_class.new(lines) }

  let(:lines) do
    [
      SalesTaxes::ReceiptLine.new(line_item: build_line_item(quantity: 2, price: '12.49'),
                                  unit_tax: SalesTaxes::Money.zero),
      SalesTaxes::ReceiptLine.new(line_item: build_line_item(price: '14.99'),
                                  unit_tax: money('1.50'))
    ]
  end

  describe '#sales_taxes' do
    it 'adds up the taxes of every line' do
      expect(receipt.sales_taxes).to eq(money('1.50'))
    end

    it 'is zero for an empty basket' do
      expect(described_class.new([]).sales_taxes).to eq(SalesTaxes::Money.zero)
    end
  end

  describe '#total' do
    it 'adds up the totals of every line' do
      expect(receipt.total).to eq(money('41.47'))
    end

    it 'is zero for an empty basket' do
      expect(described_class.new([]).total).to eq(SalesTaxes::Money.zero)
    end
  end

  it 'keeps its own copy of the lines' do
    mutable = lines.dup
    receipt = described_class.new(mutable)
    mutable.clear

    expect(receipt.lines.size).to eq(2)
  end
end
