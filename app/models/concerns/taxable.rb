module Taxable
  TAX_RATE = 10

  private
    def price_with_tax(price)
      price + price * TAX_RATE / 100
    end
end
