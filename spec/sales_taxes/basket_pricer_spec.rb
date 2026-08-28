# frozen_string_literal: true

RSpec.describe SalesTaxes::BasketPricer do
  subject(:pricer) { described_class.new }

  describe '#price' do
    it 'returns one receipt line per basket line' do
      line_items = [build_line_item(name: 'book', category: :book), build_line_item(name: 'music CD')]

      expect(pricer.price(line_items).lines.map(&:description)).to eq(['book', 'music CD'])
    end

    it 'charges the taxes due on each line' do
      receipt = pricer.price([build_line_item(quantity: 2, price: '14.99')])

      expect(receipt.lines.first.taxes).to eq(money('3.00'))
    end

    it 'prices an empty basket' do
      expect(pricer.price([]).total).to eq(SalesTaxes::Money.zero)
    end

    it 'uses the injected tax calculator' do
      calculator = instance_double(SalesTaxes::TaxCalculator, tax_for: money('0.05'))
      receipt = described_class.new(tax_calculator: calculator).price([build_line_item])

      expect(receipt.sales_taxes).to eq(money('0.05'))
    end
  end
end
