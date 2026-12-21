# frozen_string_literal: true

require 'openssl'

module IletiMerkezi
  # Configuration
  # :reek:TooManyInstanceVariables { max_instance_variables: 8 }
  class Configuration < Module
    # :reek:Attribute
    attr_accessor :endpoint,
                  :username,
                  :password,
                  :sender,
                  :public_key,
                  :secret_key,
                  :request_overrides

    alias api_url endpoint
    alias api_url= endpoint=

    ENDPOINT = 'https://api.iletimerkezi.com/v1'
    SENDER   = 'APITEST'

    def initialize # rubocop:disable Lint/MissingSuper
      @endpoint          = ENV['IM_API_URL'] || ENV['IM_ENDPOINT'] || ENDPOINT
      @username          = ENV.fetch('IM_USERNAME', nil)
      @password          = ENV.fetch('IM_PASSWORD', nil)
      @public_key        = ENV.fetch('IM_PUBLIC_KEY', nil)
      @secret_key        = ENV.fetch('IM_SECRET_KEY', nil)
      @sender            = ENV['IM_SENDER'] || SENDER
      @request_overrides = {}
    end

    def auth_method
      if public_key && secret_key
        :auth_token
      elsif username && password
        :auth_basic
      else
        raise CredentialMissingError, 'Credentials missing'
      end
    end

    def hmac
      OpenSSL::HMAC.hexdigest(
        OpenSSL::Digest.new('sha256'), secret_key.to_s, public_key.to_s
      )
    end

    # keep credentials out of logs and error reports
    def inspect
      "#<#{self.class.name} endpoint=#{endpoint.inspect} sender=#{sender.inspect}>"
    end

    # set default config
    def default_config
      self.username   = ENV.fetch('IM_USERNAME', nil)
      self.password   = ENV.fetch('IM_PASSWORD', nil)
      self.public_key = ENV.fetch('IM_PUBLIC_KEY', nil)
      self.secret_key = ENV.fetch('IM_SECRET_KEY', nil)
      true
    end

    # config resets
    def reset
      self.username   = nil
      self.password   = nil
      self.public_key = nil
      self.secret_key = nil
      true
    end
  end
end
