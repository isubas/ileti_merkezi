# frozen_string_literal: true

module IletiMerkezi
  # XmlBuilder
  module XmlBuilder
    XML_TAG = '<%<tag>s>%<content>s</%<tag>s>'

    # nil values are skipped, leaf values are xml escaped
    def hash_to_xml(hash)
      hash.each_with_object([]) do |(key, value), tags|
        next if value.nil?

        tags << (value.is_a?(Array) ? array_to_xml(key, value) : create_xml_tag(key, value))
      end.join
    end

    private

    def array_to_xml(tag, collection)
      collection.map { |item| create_xml_tag(tag, item) }
    end

    def create_xml_tag(tag, value)
      content = value.is_a?(Hash) ? hash_to_xml(value) : value.to_s.encode(xml: :text)
      format(XML_TAG, tag: tag, content: content)
    end
  end
end
