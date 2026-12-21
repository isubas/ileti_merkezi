# frozen_string_literal: true

module IletiMerkezi
  # Report
  class Report
    PATH = '/get-report'

    attr_reader :order_id, :page, :row_count

    def initialize(order_id, page: 1, row_count: 1000)
      @order_id  = order_id
      @page      = page
      @row_count = row_count
    end

    def query
      Request.new(
        path: PATH,
        payload: { order: { id: order_id, page: page, rowCount: row_count } }
      ).call
    end
  end
end
