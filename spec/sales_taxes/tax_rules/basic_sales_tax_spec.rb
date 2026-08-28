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

    it 'applies to imported goods that are not exempt' do
      expect(rule).to be_applies_to(build_product(imported: true))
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

    it 'uses the rate it was given' do
      rule = described_class.new(rate: SalesTaxes::TaxRate.new(percentage: 20))

      expect(rule.tax_for(build_product(price: '10.00'))).to eq(money('2.00'))
    end
  end

  it 'is a frozen collaborator, safe to share between threads' do
    expect(rule).to be_frozen
  end
end
