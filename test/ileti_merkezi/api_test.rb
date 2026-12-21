require 'test_helper'
require 'webmock/minitest'

class ApiTest < Minitest::Test
  BASE = 'http://sms-test.local:3000/v1'.freeze
  AUTH = { authentication: { username: 'u', password: 'p' } }.freeze
  PAGING = { page: 1, rowCount: 1000 }.freeze

  # method, args, path, expected request payload, keyword args
  CALLS = [
    [:balance, [], '/get-balance', {}],
    [:senders, [], '/get-sender', {}],
    [:cancel, [3], '/cancel-order', { order: { id: 3 } }],
    [:report, [3], '/get-report', { order: { id: 3 }.merge(PAGING) }],
    [:send, [{ sender: 'S', send_datetime: 'D', phones: ['1'], text: 'a<b' }], '/send-sms',
     { order: { sender: 'S', sendDateTime: 'D', iys: 0,
                message: [{ text: 'a<b', receipents: { number: ['1'] } }] } }],
    [:send, [{ sender: 'S', send_datetime: 'D', phones: ['1'], text: 'a', commercial: true,
               iys_list: :merchant }], '/send-sms',
     { order: { sender: 'S', sendDateTime: 'D', iys: 1, iysList: 'TACIR',
                message: [{ text: 'a', receipents: { number: ['1'] } }] } }],
    [:reports, ['2024-09-01', '2024-09-27'], '/get-reports',
     { filter: { start: '2024-09-01', end: '2024-09-27', page: 1 } }],
    [:inbox, [], '/get-inbox', { inbox: { page: 1, rowCount: 30, filter: { gsm: '505' } } },
     { filter: { gsm: '505' } }],
    [:blacklist, [], '/get-blacklist', { blacklist: PAGING }],
    [:blacklist_add, ['+90505'], '/add-blacklist', { blacklist: { number: '+90505' } }],
    [:blacklist_delete, ['+90505'], '/delete-blacklist', { blacklist: { number: '+90505' } }],
    [:groups, [], '/get-groups', {}],
    [:group, [5], '/get-group', { group: { id: 5 } }],
    [:group_add, ['A & B'], '/add-group', { group: { name: 'A & B' } }],
    [:group_edit, [5], '/edit-group', { group: { id: 5, name: 'X', parent: 1 } }, { name: 'X', parent: 1 }],
    [:group_delete, [5], '/delete-group', { group: { id: 5 } }],
    [:group_contacts, [5], '/get-group-contacts', { group: { id: 5 }.merge(PAGING) }],
    [:contact, [9], '/get-contact', { contact: { id: 9 } }],
    [:contact_add, [{ name: 'Foo', groups: { id: [7, 12] } }], '/add-contact',
     { contact: { name: 'Foo', groups: { id: [7, 12] } } }],
    [:contact_edit, [9, { id: 12, name: 'Foo' }], '/edit-contact',
     { contact: { id: 9, name: 'Foo' } }],
    [:contact_delete, [9], '/delete-contact', { contact: { id: 9 } }],
    [:contacts_search, ['foo'], '/search-contacts', { search: { key: 'foo' }.merge(PAGING) }],
    [:consent_add, [1, [{ recipient: 'r', recipient_type: :merchant, status: :approved, type: :email }]],
     '/consent/create',
     { consent: { brandCode: 1,
                  list: [{ recipient: 'r', recipientType: 'TACIR', status: 'ONAY', type: 'EPOSTA' }] } }],
    [:consent, [1, 'r'], '/consent/show',
     { consent: { brandCode: 1, type: 'MESAJ', recipient: 'r', recipientType: 'BIREYSEL' } }],
    [:consent_live, [1, 'r'], '/consent/live/check',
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

  def test_endpoints_post_json_to_configured_api_url
    CALLS.each do |name, args, path, payload, kwargs|
      stub = stub_request(:post, "#{BASE}#{path}/json")
             .with(body: JSON.generate(request: AUTH.merge(payload)),
                   headers: { 'Content-Type' => 'application/json;charset=utf-8' })
             .to_return(body: '{"response":{"status":{"code":200}}}')
      # empty ** splat becomes a positional {} on ruby < 2.6
      response = kwargs ? IletiMerkezi.public_send(name, *args, **kwargs) : IletiMerkezi.public_send(name, *args)

      assert_requested stub
      assert_equal 200, response.to_h.dig(:status, :code), name
    end
  end

  def test_https_endpoint_with_custom_port
    IletiMerkezi.configuration.api_url = 'https://sms-test.local:8443/v1/'
    stub = stub_request(:post, 'https://sms-test.local:8443/v1/get-balance/json').to_return(body: '')

    IletiMerkezi.balance
    assert_requested stub
  end
end
