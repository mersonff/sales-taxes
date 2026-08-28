# frozen_string_literal: true

RSpec.describe SalesTaxes::ReceiptLine do
  subject(:receipt_line) do
    described_class.new(line_item: build_line_item(quantity: 3, name: 'imported boxes of chocolates',
                                                   price: '11.25'),
                        unit_tax: money('0.60'))
  end

  it 'is printed with the name of the product' do
    expect(receipt_line.description).to eq('imported boxes of chocolates')
  end

  it 'is printed with the purchased quantity' do
    expect(receipt_line.quantity).to eq(3)
  end

  describe '#taxes' do
    it 'charges the unit tax once per unit' do
      expect(receipt_line.taxes).to eq(money('1.80'))
    end
  end

  describe '#total' do
    it 'adds the taxes to the shelf price of every unit' do
      expect(receipt_line.total).to eq(money('35.55'))
    end
  end

  it 'is a frozen value object' do
    expect(receipt_line).to be_frozen
  end
end
