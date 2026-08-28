# frozen_string_literal: true

RSpec.describe SalesTaxes::TaxRules::ImportDuty do
  subject(:rule) { described_class.new }

  describe '#applies_to?' do
    it 'applies to imported products' do
      expect(rule).to be_applies_to(build_product(imported: true))
    end

    it 'does not apply to domestic products' do
      expect(rule).not_to be_applies_to(build_product(imported: false))
    end
  end

  describe '#tax_for' do
    it 'charges 5% rounded up to the nearest 0.05' do
      expect(rule.tax_for(build_product(price: '11.25', imported: true))).to eq(money('0.60'))
    end

    it 'has no exemptions' do
      product = build_product(price: '10.00', category: :food, imported: true)

      expect(rule.tax_for(product)).to eq(money('0.50'))
    end

    it 'charges nothing on domestic products' do
      expect(rule.tax_for(build_product(price: '18.99'))).to eq(SalesTaxes::Money.zero)
    end

    it 'uses the rate it was given' do
      rule = described_class.new(rate: SalesTaxes::TaxRate.new(percentage: 20))

      expect(rule.tax_for(build_product(price: '10.00', imported: true))).to eq(money('2.00'))
    end
  end

  it 'is a frozen collaborator, safe to share between threads' do
    expect(rule).to be_frozen
  end
end
