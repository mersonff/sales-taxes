# frozen_string_literal: true

RSpec.describe SalesTaxes::TaxRules::TaxRule do
  subject(:rule) { described_class.new(rate: Rational(10, 100)) }

  describe '#applies_to?' do
    it 'has to be implemented by subclasses' do
      expect { rule.applies_to?(build_product) }
        .to raise_error(NotImplementedError, /must implement #applies_to\?/)
    end
  end

  describe '#tax_for' do
    let(:always_applicable) do
      Class.new(described_class) do
        def applies_to?(_product) = true
      end
    end

    let(:never_applicable) do
      Class.new(described_class) do
        def applies_to?(_product) = false
      end
    end

    it 'charges the rate on the shelf price, rounded up to the nearest 0.05' do
      tax = always_applicable.new(rate: Rational(10, 100)).tax_for(build_product(price: '14.99'))

      expect(tax).to eq(money('1.50'))
    end

    it 'charges nothing when it does not apply' do
      tax = never_applicable.new(rate: Rational(10, 100)).tax_for(build_product(price: '14.99'))

      expect(tax).to eq(SalesTaxes::Money.zero)
    end

    it 'uses the injected rounding' do
      rounding = SalesTaxes::NearestIncrementRounding.new(money('0.10'))
      tax = always_applicable.new(rate: Rational(10, 100), rounding: rounding)
                             .tax_for(build_product(price: '10.01'))

      expect(tax).to eq(money('1.10'))
    end
  end

  it 'exposes the rate as an exact fraction' do
    expect(rule.rate).to eql(Rational(1, 10))
  end
end
