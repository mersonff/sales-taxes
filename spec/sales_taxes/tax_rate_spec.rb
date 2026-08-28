# frozen_string_literal: true

RSpec.describe SalesTaxes::TaxRate do
  subject(:rate) { described_class.new(percentage: 10) }

  describe '#initialize' do
    it 'rejects a rounding increment of zero' do
      expect { described_class.new(percentage: 10, rounding_increment: SalesTaxes::Money.zero) }
        .to raise_error(ArgumentError, /rounding increment must be greater than zero/)
    end

    it 'keeps the percentage as an exact fraction' do
      expect(described_class.new(percentage: Rational(15, 2)).percentage).to eql(Rational(15, 2))
    end

    it 'returns a frozen value object' do
      expect(rate).to be_frozen
    end
  end

  describe '#on' do
    it 'charges the percentage of the shelf price' do
      expect(rate.on(money('14.99'))).to eq(money('1.50'))
    end

    it 'rounds up to the nearest 0.05' do
      expect(rate.on(money('12.49'))).to eq(money('1.25'))
    end

    it 'rounds up even the smallest fraction of a cent' do
      expect(rate.on(money('10.01'))).to eq(money('1.05'))
    end

    it 'leaves an exact multiple of the increment untouched' do
      expect(rate.on(money('47.50'))).to eq(money('4.75'))
    end

    it 'charges nothing on a price of zero' do
      expect(rate.on(SalesTaxes::Money.zero)).to eq(SalesTaxes::Money.zero)
    end

    it 'honours a different rounding increment' do
      tenths = described_class.new(percentage: 10, rounding_increment: money('0.10'))

      expect(tenths.on(money('10.01'))).to eq(money('1.10'))
    end
  end
end
