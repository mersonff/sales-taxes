# frozen_string_literal: true

# The collaborators hold no mutable state, so a single instance of each can be
# shared by concurrent callers, which is what a long running process would do.
RSpec.describe 'Pricing baskets concurrently' do
  let(:parser) { SalesTaxes::BasketParser.new }
  let(:pricer) { SalesTaxes::BasketPricer.new }
  let(:formatter) { SalesTaxes::ReceiptFormatter.new }
  let(:basket) { File.read(File.expand_path('../../data/input_3.txt', __dir__)) }

  it 'gives every thread the same receipt when they share the collaborators' do
    receipts = Array.new(16) { Thread.new { formatter.render(pricer.price(parser.parse(basket))) } }
                    .map(&:value)

    expect(receipts.uniq).to contain_exactly(<<~RECEIPT)
      1 imported bottle of perfume: 32.19
      1 bottle of perfume: 20.89
      1 packet of headache pills: 9.75
      3 imported boxes of chocolates: 35.55
      Sales Taxes: 7.90
      Total: 98.38
    RECEIPT
  end
end
