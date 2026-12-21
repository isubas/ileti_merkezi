# frozen_string_literal: true

module IletiMerkezi
  # Balance
  module Balance
    PATH = '/get-balance'

    module_function

    def query
      Request.new(path: PATH).call
    end
  end
end
