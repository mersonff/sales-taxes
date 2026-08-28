# frozen_string_literal: true

RSpec.describe SalesTaxes::CLI do
  subject(:cli) { described_class.new(input: input, output: output, error: error) }

  let(:input) { StringIO.new(basket) }
  let(:output) { StringIO.new }
  let(:error) { StringIO.new }
  let(:basket) { "2 book at 12.49\n1 music CD at 14.99\n" }

  let(:receipt) do
    <<~RECEIPT
      2 book: 24.98
      1 music CD: 16.49
      Sales Taxes: 1.50
      Total: 41.47
    RECEIPT
  end

  describe '#run' do
    context 'without arguments' do
      it 'prints the receipt of the basket read from the input' do
        cli.run

        expect(output.string).to eq(receipt)
      end

      it 'reports success' do
        expect(cli.run).to eq(described_class::EXIT_SUCCESS)
      end
    end

    context 'with file arguments' do
      let(:input) { StringIO.new }

      it 'prints the receipt of the given basket' do
        cli.run([basket_path('input_1.txt')])

        expect(output.string).to eq(<<~RECEIPT)
          2 book: 24.98
          1 music CD: 16.49
          1 chocolate bar: 0.85
          Sales Taxes: 1.50
          Total: 42.32
        RECEIPT
      end

      it 'separates the receipts of several baskets with a blank line' do
        cli.run([basket_path('input_1.txt'), basket_path('input_2.txt')])

        expect(output.string).to include("Total: 42.32\n\n1 imported box of chocolates: 10.50")
      end
    end

    context 'when the basket cannot be parsed' do
      let(:basket) { "2 book at 12.49\nnot a basket line\n" }

      it 'explains the problem on the error stream' do
        cli.run

        expect(error.string).to match(/\Aerror: cannot parse basket line/)
      end

      it 'reports a failure' do
        expect(cli.run).to eq(described_class::EXIT_FAILURE)
      end

      it 'prints no receipt' do
        cli.run

        expect(output.string).to be_empty
      end
    end

    context 'when the file does not exist' do
      it 'explains the problem and reports a failure' do
        expect(cli.run(['no/such/basket.txt'])).to eq(described_class::EXIT_FAILURE)
        expect(error.string).to match(/\Aerror: .*no\/such\/basket\.txt/)
      end
    end
  end

  def basket_path(name)
    File.expand_path("../../data/#{name}", __dir__)
  end
end
