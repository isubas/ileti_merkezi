require 'test_helper'
require 'webmock/minitest'

class ApiTest < Minitest::Test
  BASE = 'http://sms-test.local:3000/v1'.freeze
  AUTH = '<authentication><username>u</username><password>p</password></authentication>'.freeze

  # method, args, path, expected <request> children (xml) or request hash (json), keyword args
  XML_CALLS = [
    [:senders, [], '/get-sender', ''],
    [:inbox, [], '/get-inbox',
     '<inbox><page>1</page><rowCount>30</rowCount><filter><gsm>505</gsm></filter></inbox>',
     { filter: { gsm: '505' } }],
    [:blacklist, [], '/get-blacklist', '<blacklist><page>1</page><rowCount>1000</rowCount></blacklist>'],
    [:blacklist_add, ['+90505'], '/add-blacklist', '<blacklist><number>+90505</number></blacklist>'],
    [:blacklist_delete, ['+90505'], '/delete-blacklist', '<blacklist><number>+90505</number></blacklist>'],
    [:groups, [], '/get-groups', ''],
    [:group_add, ['A & B'], '/add-group', '<group><name>A &amp; B</name></group>'],
    [:group_edit, [5], '/edit-group',
     '<group><id>5</id><name>X</name><parent>1</parent></group>', { name: 'X', parent: 1 }],
    [:group_delete, [5], '/delete-group', '<group><id>5</id></group>'],
    [:group_contacts, [5], '/get-group-contacts',
     '<group><id>5</id><page>1</page><rowCount>1000</rowCount></group>'],
    [:contact, [9], '/get-contact', '<contact><id>9</id></contact>'],
    [:contact_add, [{ name: 'Foo', groups: { id: [7, 12] } }], '/add-contact',
     '<contact><name>Foo</name><groups><id>7</id><id>12</id></groups></contact>'],
    [:contact_edit, [9, { name: 'Foo' }], '/edit-contact', '<contact><id>9</id><name>Foo</name></contact>'],
    [:contact_delete, [9], '/delete-contact', '<contact><id>9</id></contact>'],
    [:contacts_search, ['foo'], '/search-contacts',
     '<search><key>foo</key><page>1</page><rowCount>1000</rowCount></search>'],
    [:cancel, [3], '/cancel-order', '<order><id>3</id></order>'],
    [:report, [3], '/get-report', '<order><id>3</id><page>1</page><rowCount>1000</rowCount></order>'],
    [:send, [{ sender: 'S', send_datetime: 'D', phones: ['1'], text: 'a<b', commercial: true,
               iys_list: :merchant }],
     '/send-sms',
     '<order><sender>S</sender><sendDateTime>D</sendDateTime><iys>1</iys><iysList>TACIR</iysList>' \
     '<message><text>a&lt;b</text><receipents><number>1</number></receipents></message></order>']
  ].freeze

  JSON_CALLS = [
    [:reports, ['2024-09-01', '2024-09-27'], '/get-reports/json',
     { filter: { start: '2024-09-01', end: '2024-09-27', page: 1 } }],
    [:group, [5], '/get-group/json', { group: { id: 5 } }],
    [:consent_add, [1, [{ recipient: 'r', recipient_type: :merchant, status: :approved, type: :email }]],
     '/consent/create/json',
     { consent: { brandCode: 1,
                  list: [{ recipient: 'r', recipientType: 'TACIR', status: 'ONAY', type: 'EPOSTA' }] } }],
    [:consent, [1, 'r'], '/consent/show/json',
     { consent: { brandCode: 1, type: 'MESAJ', recipient: 'r', recipientType: 'BIREYSEL' } }],
    [:consent_live, [1, 'r'], '/consent/live/check/json',
     { consent: { brandCode: 1, type: 'MESAJ', recipientType: 'BIREYSEL', recipients: { recipient: ['r'] } } }]
  ].freeze

  def setup
    config = IletiMerkezi.configuration = IletiMerkezi::Configuration.new
    config.reset
    config.username = 'u'
    config.password = 'p'
    config.api_url  = BASE
  end

  def teardown
    IletiMerkezi.configuration = IletiMerkezi::Configuration.new
  end

  def test_xml_endpoints_hit_configured_api_url
    XML_CALLS.each do |name, args, path, xml, kwargs|
      stub = stub_request(:post, BASE + path)
             .with(body: "<request>#{AUTH}#{xml}</request>")
             .to_return(body: '<response><status><code>200</code></status></response>')
      # empty ** splat becomes a positional {} on ruby < 2.6
      response = kwargs ? IletiMerkezi.public_send(name, *args, **kwargs) : IletiMerkezi.public_send(name, *args)

      assert_requested stub
      assert_equal '200', response.to_h.dig(:status, :code), name
    end
  end

  def test_json_endpoints
    auth = { authentication: { username: 'u', password: 'p' } }
    JSON_CALLS.each do |name, args, path, payload|
      stub = stub_request(:post, BASE + path)
             .with(body: JSON.generate(request: auth.merge(payload)),
                   headers: { 'Content-Type' => 'application/json;charset=utf-8' })
             .to_return(body: '{"response":{"status":{"code":200}}}')
      response = IletiMerkezi.public_send(name, *args)

      assert_requested stub
      assert_equal 200, response.to_h.dig(:status, :code), name
    end
  end

  def test_https_endpoint_with_custom_port
    IletiMerkezi.configuration.api_url = 'https://sms-test.local:8443/v1/'
    stub = stub_request(:post, 'https://sms-test.local:8443/v1/get-balance').to_return(body: '')

    IletiMerkezi.balance
    assert_requested stub
  end
end
