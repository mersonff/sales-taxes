# frozen_string_literal: true

module SalesTaxes
  # Command line entry point: prints the receipt of every basket given as a
  # file argument, or of the basket read from standard input.
  class CLI
    EXIT_SUCCESS = 0
    EXIT_FAILURE = 1
    RECEIPT_SEPARATOR = "\n"

    def initialize(input: $stdin, output: $stdout, error: $stderr,
                   parser: BasketParser.new, pricer: BasketPricer.new,
                   formatter: ReceiptFormatter.new)
      @input = input
      @output = output
      @error = error
      @parser = parser
      @pricer = pricer
      @formatter = formatter
      freeze
    end

    # @param argv [Array<String>] paths of the baskets to price
    # @return [Integer] the process exit status
    def run(argv = [])
      baskets(argv).each_with_index do |basket, index|
        output.print(RECEIPT_SEPARATOR) if index.positive?
        output.print(formatter.render(pricer.price(parser.parse(basket))))
      end
      EXIT_SUCCESS
    rescue Error, SystemCallError => e
      error.puts("error: #{e.message}")
      EXIT_FAILURE
    end

    private

    attr_reader :input, :output, :error, :parser, :pricer, :formatter

    def baskets(argv)
      return [input.read] if argv.empty?

      argv.map { |path| File.read(path) }
    end
  end
end
