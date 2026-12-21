# frozen_string_literal: true

module IletiMerkezi
  # Sms
  class Sms
    attr_reader :messages, :sender, :send_datetime, :iys

    PATH = '/send-sms'
    IYS_LISTS = %w[BIREYSEL TACIR].freeze

    def initialize(params = {})
      @messages      = build_messages(params)
      @send_datetime = params.fetch(:send_datetime, Time.now.strftime('%d/%m/%Y %H:%M'))
      @sender        = params.fetch(:sender, IletiMerkezi.configuration.sender)
      # iys: :individual or :merchant queries recipients on that IYS list (commercial messages),
      # nil/false sends without an IYS query
      @iys           = params[:iys]
    end

    def send
      Request.new(path: PATH, payload: { order: order }).call
    end

    def order
      {
        sender: sender,
        sendDateTime: send_datetime,
        iys: iys ? 1 : 0,
        iysList: iys_list,
        message: messages.map(&:to_h)
      }
    end

    private

    def iys_list
      return unless iys

      list = Api.term(iys)
      IYS_LISTS.include?(list) ? list : raise(ArgumentError, 'iys must be :individual or :merchant')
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
