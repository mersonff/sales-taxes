# frozen_string_literal: true

# The three baskets given in the challenge, priced end to end.
RSpec.describe 'Printing the receipt of a shopping basket' do
  baskets = {
    'input_1.txt' => <<~RECEIPT,
      2 book: 24.98
      1 music CD: 16.49
      1 chocolate bar: 0.85
      Sales Taxes: 1.50
      Total: 42.32
    RECEIPT
    'input_2.txt' => <<~RECEIPT,
      1 imported box of chocolates: 10.50
      1 imported bottle of perfume: 54.65
      Sales Taxes: 7.65
      Total: 65.15
    RECEIPT
    'input_3.txt' => <<~RECEIPT
      1 imported bottle of perfume: 32.19
      1 bottle of perfume: 20.89
      1 packet of headache pills: 9.75
      3 imported boxes of chocolates: 35.55
      Sales Taxes: 7.90
      Total: 98.38
    RECEIPT
  }.freeze

  baskets.each do |basket, expected_receipt|
    it "prints the expected receipt for #{basket}" do
      output = StringIO.new
      status = SalesTaxes::CLI.new(output: output).run([File.expand_path("../../data/#{basket}", __dir__)])

      expect(output.string).to eq(expected_receipt)
      expect(status).to eq(SalesTaxes::CLI::EXIT_SUCCESS)
    end
  end
end
