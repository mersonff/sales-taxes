# frozen_string_literal: true

RSpec.describe SalesTaxes::LineItem do
  describe '#initialize' do
    it 'rejects a quantity of zero' do
      expect { build_line_item(quantity: 0) }
        .to raise_error(ArgumentError, /quantity must be a positive Integer/)
    end

    it 'rejects a negative quantity' do
      expect { build_line_item(quantity: -1) }
        .to raise_error(ArgumentError, /quantity must be a positive Integer/)
    end

    it 'rejects a fractional quantity' do
      expect { build_line_item(quantity: 1.5) }
        .to raise_error(ArgumentError, /quantity must be a positive Integer/)
    end

    it 'returns a frozen value object' do
      expect(build_line_item).to be_frozen
    end
  end

  describe '#unit_price' do
    it 'is the shelf price of the product' do
      expect(build_line_item(quantity: 3, price: '11.25').unit_price).to eq(money('11.25'))
    end
  end

  it 'exposes the quantity and the product' do
    line_item = build_line_item(quantity: 2, name: 'book')

    expect(line_item.quantity).to eq(2)
    expect(line_item.product.name).to eq('book')
  end
end
