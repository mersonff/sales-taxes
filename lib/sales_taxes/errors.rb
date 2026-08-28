# frozen_string_literal: true

module SalesTaxes
  # Base class for every error raised by this library, so that callers can
  # rescue the whole domain with a single class.
  class Error < StandardError; end

  # Raised when a basket line does not follow the expected input format.
  class ParseError < Error; end
end
