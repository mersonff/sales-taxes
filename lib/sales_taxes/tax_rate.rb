# frozen_string_literal: true

module SalesTaxes
  # A tax percentage together with the rounding it requires.
  #
  # "For a tax rate of n%, a shelf price of p contains (np/100 rounded up to
  # the nearest 0.05) amount of sales tax."
  #
  # The increment is configurable so that the rounding rule can change without
  # touching the tax rules that use it.
  class TaxRate
    DEFAULT_ROUNDING_INCREMENT = Money.new(5)
    PERCENT = 100

    attr_reader :percentage, :rounding_increment

    def initialize(percentage:, rounding_increment: DEFAULT_ROUNDING_INCREMENT)
      raise ArgumentError, 'rounding increment must be greater than zero' unless rounding_increment.cents.positive?

      @percentage = Rational(percentage)
      @rounding_increment = rounding_increment
      freeze
    end

    # @param price [Money] a shelf price, taxes excluded
    # @return [Money] the tax due on that price, rounded up to the increment
    def on(price)
      exact_cents = price.cents * percentage / PERCENT
      steps = Rational(exact_cents, rounding_increment.cents).ceil
      Money.new(steps * rounding_increment.cents)
    end
  end
end
