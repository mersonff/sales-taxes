# frozen_string_literal: true

RSpec.describe SalesTaxes::Money do
  describe '.parse' do
    it 'reads an amount with two decimal places' do
      expect(described_class.parse('12.49').cents).to eq(1249)
    end

    it 'reads an amount with a single decimal place' do
      expect(described_class.parse('0.5').cents).to eq(50)
    end

    it 'reads an amount without decimals' do
      expect(described_class.parse('47').cents).to eq(4700)
    end

    it 'ignores surrounding whitespace' do
      expect(described_class.parse('  10.00  ')).to eq(described_class.new(1000))
    end

    it 'rejects amounts that are not decimal numbers' do
      expect { described_class.parse('twelve') }
        .to raise_error(ArgumentError, /invalid monetary amount/)
    end

    it 'rejects amounts with more than two decimal places' do
      expect { described_class.parse('1.234') }
        .to raise_error(ArgumentError, /invalid monetary amount/)
    end
  end

  describe '.zero' do
    it 'is an amount of no cents' do
      expect(described_class.zero.cents).to eq(0)
    end
  end

  describe '#initialize' do
    it 'rejects non integer amounts, so that precision is never lost' do
      expect { described_class.new(12.49) }
        .to raise_error(ArgumentError, /cents must be an Integer/)
    end

    it 'returns a frozen value object' do
      expect(described_class.new(100)).to be_frozen
    end
  end

  describe '#+' do
    it 'adds two amounts' do
      expect(described_class.parse('12.49') + described_class.parse('0.85'))
        .to eq(described_class.parse('13.34'))
    end
  end

  describe '#*' do
    it 'multiplies an amount by a quantity' do
      expect(described_class.parse('12.49') * 3).to eq(described_class.parse('37.47'))
    end
  end

  describe '#<=>' do
    it 'orders amounts by their value' do
      expect(described_class.parse('1.00')).to be < described_class.parse('1.05')
    end

    it 'considers equal amounts equal' do
      expect(described_class.parse('1.00')).to eq(described_class.new(100))
    end

    it 'is not comparable with other types' do
      expect(described_class.parse('1.00') <=> 100).to be_nil
    end

    it 'is not equal to other types' do
      expect(described_class.parse('1.00')).not_to eq(100)
    end
  end

  describe '#eql? and #hash' do
    it 'treats equal amounts as the same hash key' do
      amounts = { described_class.new(100) => :one }

      expect(amounts[described_class.parse('1.00')]).to eq(:one)
    end

    it 'is not eql? to other types' do
      expect(described_class.new(100)).not_to eql(100)
    end
  end

  describe '#to_s' do
    it 'always shows two decimal places' do
      expect(described_class.parse('0.5').to_s).to eq('0.50')
    end

    it 'shows amounts above one unit' do
      expect(described_class.new(6515).to_s).to eq('65.15')
    end

    it 'shows zero' do
      expect(described_class.zero.to_s).to eq('0.00')
    end
  end

  describe '#inspect' do
    it 'shows the class and the amount' do
      expect(described_class.new(1249).inspect).to eq('#<SalesTaxes::Money 12.49>')
    end
  end
end
