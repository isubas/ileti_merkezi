# frozen_string_literal: true

module IletiMerkezi
  # Account
  # Legacy endpoint: not part of the documented v1 API, ignores config.endpoint
  # and needs username/password.
  class Account
    PATH =
      'https://dev.iletimerkezi.com/index.php?function=api&' \
      '&special_username=Ns_eemsm&special_password=_Arg_ns_mmm'

    class << self
      include XmlBuilder

      def info
        config  = IletiMerkezi.configuration
        body    = hash_to_xml(
          userInfo: { userName: config.username, userPassword: config.password }
        )
        request     = Request.new(body: body, format: :xml)
        request.uri = URI.parse("#{PATH}&obj1=getUserInfo")
        request.call
      end
    end
  end
end
