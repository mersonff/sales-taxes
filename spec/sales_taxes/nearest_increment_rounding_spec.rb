# frozen_string_literal: true

RSpec.describe SalesTaxes::NearestIncrementRounding do
  subject(:rounding) { described_class.new(money('0.05')) }

  describe '#initialize' do
    it 'rejects an increment of zero' do
      expect { described_class.new(SalesTaxes::Money.zero) }
        .to raise_error(ArgumentError, /increment must be greater than zero/)
    end
  end

  describe '#round_up' do
    it 'leaves an amount that already is a multiple of the increment untouched' do
      expect(rounding.round_up(150)).to eq(money('1.50'))
    end

    it 'rounds a fractional amount up to the next increment' do
      expect(rounding.round_up(Rational(1249, 10))).to eq(money('1.25'))
    end

    it 'rounds up even when the remainder is tiny' do
      expect(rounding.round_up(Rational(5001, 100))).to eq(money('0.55'))
    end

    it 'keeps zero at zero' do
      expect(rounding.round_up(0)).to eq(SalesTaxes::Money.zero)
    end

    it 'honours a different increment' do
      expect(described_class.new(money('0.10')).round_up(101)).to eq(money('1.10'))
    end
  end
end
