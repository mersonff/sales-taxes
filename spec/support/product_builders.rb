# frozen_string_literal: true

# Small builders that keep the examples focused on the behaviour under test.
module ProductBuilders
  def build_product(name: 'widget', price: '10.00', category: :other, imported: false)
    SalesTaxes::Product.new(
      name: name,
      price: price.is_a?(SalesTaxes::Money) ? price : SalesTaxes::Money.parse(price),
      category: category,
      imported: imported
    )
  end

  def build_line_item(quantity: 1, **product_attributes)
    SalesTaxes::LineItem.new(quantity: quantity, product: build_product(**product_attributes))
  end

  def money(amount)
    SalesTaxes::Money.parse(amount)
  end
end

RSpec.configure do |config|
  config.include ProductBuilders
end
