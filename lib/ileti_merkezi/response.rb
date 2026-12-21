# frozen_string_literal: true

require 'forwardable'

module IletiMerkezi
  # Response
  class Response
    extend Forwardable

    def_delegators :status, :message, :error?, :info?, :success?

    attr_reader :response, :code, :body

    def initialize(response)
      @response = response
      @code     = response.code.to_i
      @body     = response.body
    end

    def status
      Status.find(code)
    end

    def to_h
      text = body.to_s.dup.force_encoding('utf-8')
      return flat_xml(text) unless text.lstrip.start_with?('{')

      hash = JSON.parse(text, symbolize_names: true)
      hash.fetch(:response, hash)
    rescue JSON::ParserError
      {}
    end

    alias to_hash to_h

    private

    XML_ENTITIES = { 'lt' => '<', 'gt' => '>', 'quot' => '"', 'apos' => "'", 'amp' => '&' }.freeze
    private_constant :XML_ENTITIES

    # shortcut: reads only the flat <userInfo> document of the legacy account info
    # service (anything else, e.g. an html error page, gives {}); use a real xml
    # parser if another xml service is ever needed
    def flat_xml(text)
      content = text[%r{<userInfo>(.*)</userInfo>}m, 1].to_s
      fields = %r{<(\w+)\s*/>|<(\w+)>(?:<!\[CDATA\[(.*?)\]\]>|([^<]*))</\2>}m
      content.scan(fields).map do |empty_tag, tag, cdata, value|
        [(empty_tag || tag).to_sym, cdata || xml_text(value)]
      end.to_h
    end

    def xml_text(value)
      return if value.to_s.empty?

      value.gsub(/&(?:#(\d+)|#x(\h+)|(lt|gt|quot|apos|amp));/) do
        decimal, hex, name = Regexp.last_match.captures
        next XML_ENTITIES[name] if name

        [decimal ? decimal.to_i : hex.hex].pack('U')
      end
    end
  end
end
