# frozen_string_literal: true

module IletiMerkezi
  # Sms
  class Sms
    attr_reader :messages, :sender, :send_datetime, :commercial, :iys_list

    PATH = '/send-sms'
    IYS_LISTS = %w[BIREYSEL TACIR].freeze

    def initialize(params = {})
      @messages      = build_messages(params)
      @send_datetime = params.fetch(:send_datetime, Time.now.strftime('%d/%m/%Y %H:%M'))
      @sender        = params.fetch(:sender, IletiMerkezi.configuration.sender)
      # Same as the panel: is the message commercial? If so recipients are checked
      # on the chosen IYS list (:individual or :merchant).
      @commercial    = params.fetch(:commercial, false)
      @iys_list      = params.fetch(:iys_list, :individual)
    end

    def send
      Request.new(path: PATH, payload: { order: order }).call
    end

    def order
      {
        sender: sender,
        sendDateTime: send_datetime,
        iys: commercial ? 1 : 0,
        iysList: commercial ? api_iys_list : nil,
        message: messages.map(&:to_h)
      }
    end

    private

    def api_iys_list
      list = Api.term(iys_list)
      return list if IYS_LISTS.include?(list)

      raise ArgumentError, 'iys_list must be :individual or :merchant'
    end

    def build_messages(params)
      messages = params.fetch(
        :messages,
        [
          {
            phones: params.fetch(:phones, []),
            text: params.fetch(:text, '')
          }
        ]
      )
      messages.map { |message| Message.new(*message.values_at(:phones, :text)) }
    end
  end
end
