require 'test_helper'

class ResponseTest < Minitest::Test
  FakeHttp = Struct.new(:code, :body)

  def to_h(body)
    IletiMerkezi::Response.new(FakeHttp.new('200', body)).to_h
  end

  def test_json
    assert_equal({ status: { code: 200 } }, to_h('{"response":{"status":{"code":200}}}'))
  end

  def test_legacy_user_info_xml
    xml = "<userInfo>\n<name>A &amp; B &#199;&#x131;</name><email/><gsm></gsm></userInfo>"

    assert_equal({ name: 'A & B Çı', email: nil, gsm: nil }, to_h(xml))
  end

  def test_legacy_user_info_xml_cdata
    xml = '<userInfo><bill_address><![CDATA[A & B <C>]]></bill_address></userInfo>'

    assert_equal({ bill_address: 'A & B <C>' }, to_h(xml))
  end

  def test_unknown_bodies_give_empty_hash
    assert_equal({}, to_h('<html><title>502</title></html>'))
    assert_equal({}, to_h('{broken'))
    assert_equal({}, to_h(nil))
  end
end
