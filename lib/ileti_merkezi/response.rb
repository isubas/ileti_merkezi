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

    XML_ENTITIES = {
      '&lt;' => '<', '&gt;' => '>', '&quot;' => '"', '&apos;' => "'", '&amp;' => '&'
    }.freeze
    private_constant :XML_ENTITIES

    # shortcut: only reads leaf tags of a flat document, which is all the legacy
    # account info service returns; use a real xml parser if nested data is needed
    def flat_xml(text)
      text.scan(%r{<(\w+)>([^<]*)</\1>}).map do |tag, value|
        value = value.gsub(/&(?:lt|gt|quot|apos|amp);/, XML_ENTITIES)
        [tag.to_sym, (value unless value.empty?)]
      end.to_h
    end
  end
end
