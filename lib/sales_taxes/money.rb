# frozen_string_literal: true

module SalesTaxes
  # An exact monetary amount.
  #
  # Amounts are kept as an integer number of cents so that arithmetic is never
  # affected by floating point representation errors.
  class Money
    include Comparable

    CENTS_PER_UNIT = 100
    AMOUNT_FORMAT = /\A(?<units>\d+)(?:\.(?<cents>\d{1,2}))?\z/

    attr_reader :cents

    class << self
      def zero
        new(0)
      end

      # Builds an amount from its decimal representation, e.g. "12.49".
      def parse(text)
        match = AMOUNT_FORMAT.match(text.to_s.strip)
        raise ArgumentError, "invalid monetary amount: #{text.inspect}" if match.nil?

        new(match[:units].to_i * CENTS_PER_UNIT + match[:cents].to_s.ljust(2, '0').to_i)
      end
    end

    def initialize(cents)
      raise ArgumentError, "cents must be an Integer, got #{cents.class}" unless cents.is_a?(Integer)

      @cents = cents
      freeze
    end

    def +(other)
      self.class.new(cents + other.cents)
    end

    def *(factor)
      self.class.new(cents * factor)
    end

    def <=>(other)
      return nil unless other.is_a?(self.class)

      cents <=> other.cents
    end

    def eql?(other)
      other.is_a?(self.class) && cents == other.cents
    end

    def hash
      [self.class, cents].hash
    end

    def to_s
      format('%d.%02d', *cents.divmod(CENTS_PER_UNIT))
    end

    def inspect
      "#<#{self.class} #{self}>"
    end
  end
end
