# frozen_string_literal: true

module IletiMerkezi
  # Request
  # :reek:TooManyInstanceVariables { max_instance_variables: 6 }
  class Request
    DEFAULT_OPTIONS = {
      verify_mode: OpenSSL::SSL::VERIFY_PEER,
      read_timeout: 30,
      open_timeout: 30
    }.freeze

    HEADERS = {
      xml: { 'accept' => 'xml', 'content-type' => 'text/xml;charset=utf-8' },
      json: { 'accept' => 'application/json', 'content-type' => 'application/json;charset=utf-8' }
    }.freeze

    private_constant :DEFAULT_OPTIONS
    private_constant :HEADERS

    # :reek:Attribute
    attr_writer :uri

    # payload: children of the request object, e.g. { order: { id: 1 } }
    # format :json posts to the "/json" variant of the path; :xml is only for
    # callers that bring their own body
    def initialize(body: nil, payload: {}, path: '', format: :json)
      @config  = IletiMerkezi.configuration
      @payload = payload
      @body    = body
      @format  = format
      path    += '/json' if format == :json
      @uri     = URI.parse(@config.endpoint.to_s.chomp('/') + path)
    end

    def call
      req      = Net::HTTP::Post.new(@uri.request_uri, HEADERS.fetch(@format))
      req.body = @body || body
      Response.new http.request(req)
    end

    private

    attr_reader :config, :uri, :payload

    def body
      JSON.generate(request: { authentication: Authentication.to_hash }.merge(prune(payload)))
    end

    # optional values left nil are not sent
    def prune(value)
      case value
      when Hash
        value.compact.map { |key, item| [key, prune(item)] }.to_h
      when Array then value.map { |item| prune(item) }
      else value
      end
    end

    # SSL and port follow the endpoint, so http://localhost:3000 style test servers work
    def http
      options = DEFAULT_OPTIONS.merge(use_ssl: uri.scheme == 'https')
                               .merge(config.request_overrides)
      http_configure(Net::HTTP.new(uri.hostname, uri.port), options)
    end

    def http_configure(http, options)
      options.each do |option, value|
        setter = "#{option.to_sym}="
        http.send(setter, value) if http.respond_to?(setter)
      end
      http
    end
  end
end
