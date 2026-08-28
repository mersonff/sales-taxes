# frozen_string_literal: true

RSpec.describe SalesTaxes::Product do
  describe '#initialize' do
    it 'defaults to the "other" category' do
      expect(build_product.category).to eq(:other)
    end

    it 'defaults to a domestic product' do
      expect(build_product).not_to be_imported
    end

    it 'rejects unknown categories' do
      expect { build_product(category: :furniture) }
        .to raise_error(ArgumentError, /unknown category/)
    end

    it 'returns a frozen value object' do
      expect(build_product).to be_frozen
    end
  end

  describe '#imported?' do
    it 'is true for imported products' do
      expect(build_product(imported: true)).to be_imported
    end
  end

  it 'exposes the name and the shelf price' do
    product = build_product(name: 'music CD', price: '14.99')

    expect(product).to have_attributes(name: 'music CD', price: money('14.99'))
  end
end
