# frozen_string_literal: true

RSpec.describe SalesTaxes::TaxRules::BasicSalesTax do
  subject(:rule) { described_class.new }

  describe '#applies_to?' do
    %i[book food medical].each do |category|
      it "exempts #{category} products" do
        expect(rule).not_to be_applies_to(build_product(category: category))
      end
    end

    it 'applies to everything else' do
      expect(rule).to be_applies_to(build_product(category: :other))
    end
  end

  describe '#tax_for' do
    it 'charges 10% rounded up to the nearest 0.05' do
      expect(rule.tax_for(build_product(price: '14.99'))).to eq(money('1.50'))
    end

    it 'charges nothing on exempt products' do
      expect(rule.tax_for(build_product(price: '12.49', category: :book)))
        .to eq(SalesTaxes::Money.zero)
    end

    it 'rounds up even the smallest fraction of a cent' do
      expect(rule.tax_for(build_product(price: '10.01'))).to eq(money('1.05'))
    end
  end
end
