# frozen_string_literal: true

RSpec.describe SalesTaxes::TaxCalculator do
  subject(:calculator) { described_class.new }

  describe '#tax_for' do
    it 'charges nothing on an exempt domestic product' do
      product = build_product(price: '12.49', category: :book)

      expect(calculator.tax_for(product)).to eq(SalesTaxes::Money.zero)
    end

    it 'charges the basic sales tax on a domestic product' do
      expect(calculator.tax_for(build_product(price: '14.99'))).to eq(money('1.50'))
    end

    it 'charges only the import duty on an exempt imported product' do
      product = build_product(price: '10.00', category: :food, imported: true)

      expect(calculator.tax_for(product)).to eq(money('0.50'))
    end

    it 'adds up both taxes on an imported taxable product' do
      product = build_product(price: '47.50', imported: true)

      expect(calculator.tax_for(product)).to eq(money('7.15'))
    end

    it 'uses the injected rules' do
      calculator = described_class.new(rules: [SalesTaxes::TaxRules::ImportDuty.new])

      expect(calculator.tax_for(build_product(price: '14.99'))).to eq(SalesTaxes::Money.zero)
    end
  end

  it 'keeps its own copy of the rules' do
    rules = [SalesTaxes::TaxRules::ImportDuty.new]
    calculator = described_class.new(rules: rules)
    rules.clear

    expect(calculator.rules.size).to eq(1)
  end
end
