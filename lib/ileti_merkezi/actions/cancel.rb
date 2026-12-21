# frozen_string_literal: true

module IletiMerkezi
  # Cancel
  class Cancel
    PATH = '/cancel-order'

    attr_reader :order_id

    def initialize(order_id)
      @order_id = order_id
    end

    def confirm
      Request.new(path: PATH, payload: { order: { id: order_id } }).call
    end
  end
end
