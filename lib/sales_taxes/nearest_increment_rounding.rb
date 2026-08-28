# frozen_string_literal: true

module SalesTaxes
  # Rounds an exact amount up to the nearest multiple of an increment.
  #
  # The challenge requires taxes to be rounded up to the nearest 0.05, so the
  # rule is expressed as a collaborator instead of being hard coded into the
  # tax rules themselves.
  class NearestIncrementRounding
    attr_reader :increment

    def initialize(increment)
      raise ArgumentError, 'increment must be greater than zero' unless increment.cents.positive?

      @increment = increment
      freeze
    end

    # @param exact_cents [Integer, Rational] an unrounded amount in cents
    # @return [Money] the amount rounded up to the next increment
    def round_up(exact_cents)
      steps = Rational(exact_cents, increment.cents).ceil
      Money.new(steps * increment.cents)
    end
  end
end
