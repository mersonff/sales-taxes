# frozen_string_literal: true

module SalesTaxes
  # Renders a receipt in the format required by the challenge.
  class ReceiptFormatter
    SALES_TAXES_LABEL = 'Sales Taxes'
    TOTAL_LABEL = 'Total'

    def initialize
      freeze
    end

    # @return [String] the receipt, one line per item followed by the totals
    def render(receipt)
      rows = receipt.lines.map { |line| "#{line.quantity} #{line.description}: #{line.total}" }
      rows << "#{SALES_TAXES_LABEL}: #{receipt.sales_taxes}"
      rows << "#{TOTAL_LABEL}: #{receipt.total}"
      rows.map { |row| "#{row}\n" }.join
    end
  end
end
