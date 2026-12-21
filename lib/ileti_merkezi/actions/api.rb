# frozen_string_literal: true

module IletiMerkezi
  # Thin wrappers for the remaining https://www.toplusmsapi.com endpoints.
  # Every method returns an IletiMerkezi::Response.
  # :reek:TooManyMethods
  module Api
    # English names for the Turkish values the API expects.
    # Unknown values are passed through unchanged, so raw API values still work.
    TERMS = {
      individual: 'BIREYSEL', merchant: 'TACIR',
      message: 'MESAJ', email: 'EPOSTA', call: 'ARAMA',
      approved: 'ONAY', rejected: 'RET'
    }.freeze
    CONSENT_KEYS = { recipient_type: :recipientType, consent_date: :consentDate }.freeze

    def self.term(value)
      TERMS.fetch(value.to_s.downcase.to_sym, value)
    end

    # --- SMS ---

    def senders
      request('/get-sender')
    end

    # Order summaries between two dates (Y-m-d)
    def reports(start_date, end_date, page: 1)
      request('/get-reports/json',
              { filter: { start: start_date, end: end_date, page: page } }, :json)
    end

    # Incoming messages. filter: { start: 'Y-m-d H:i:s', end: 'Y-m-d H:i:s', gsm: '...' }
    def inbox(page: 1, row_count: 30, filter: nil)
      request('/get-inbox', inbox: { page: page, rowCount: row_count, filter: filter })
    end

    # --- Blacklist ---

    # filter: { start: 'Y-m-d H:i:s', end: 'Y-m-d H:i:s' }
    def blacklist(page: 1, row_count: 1000, filter: nil)
      request('/get-blacklist', blacklist: { filter: filter, page: page, rowCount: row_count })
    end

    def blacklist_add(number)
      request('/add-blacklist', blacklist: { number: number })
    end

    def blacklist_delete(number)
      request('/delete-blacklist', blacklist: { number: number })
    end

    # --- Contact groups ---

    def groups
      request('/get-groups')
    end

    def group(id)
      request('/get-group/json', { group: { id: id } }, :json)
    end

    def group_add(name, parent: nil)
      request('/add-group', group: { name: name, parent: parent })
    end

    def group_edit(id, name:, parent: nil)
      request('/edit-group', group: { id: id, name: name, parent: parent })
    end

    def group_delete(id)
      request('/delete-group', group: { id: id })
    end

    def group_contacts(id, page: 1, row_count: 1000)
      request('/get-group-contacts', group: { id: id, page: page, rowCount: row_count })
    end

    # --- Contacts ---

    def contact(id)
      request('/get-contact', contact: { id: id })
    end

    # attributes are sent as is:
    # { name: 'Foo', surname: 'Bar', email: 'a@b.c', gsm: '+90505...',
    #   custom_fields: { custom_field: [{ id: 1, value: 'x' }] }, groups: { id: [7, 12] } }
    def contact_add(attributes)
      request('/add-contact', contact: attributes)
    end

    def contact_edit(id, attributes)
      request('/edit-contact', contact: { id: id }.merge(attributes))
    end

    def contact_delete(id)
      request('/delete-contact', contact: { id: id })
    end

    def contacts_search(key, page: 1, row_count: 1000)
      request('/search-contacts', search: { key: key, page: page, rowCount: row_count })
    end

    # --- Consent (IYS) ---

    # list: [{ recipient: '+90505...', recipient_type: :individual, source: 'HS_WEB',
    #          status: :approved, type: :message, consent_date: '2026-01-07 23:50:00' }]
    def consent_add(brand_code, list)
      items = list.map do |item|
        item.map { |key, value| [CONSENT_KEYS.fetch(key, key), Api.term(value)] }.to_h
      end
      request('/consent/create/json', { consent: { brandCode: brand_code, list: items } }, :json)
    end

    # Consent stored at iletimerkezi
    # type: :message, :email or :call - recipient_type: :individual or :merchant
    def consent(brand_code, recipient, type: :message, recipient_type: :individual)
      request('/consent/show/json',
              { consent: { brandCode: brand_code, type: Api.term(type), recipient: recipient,
                           recipientType: Api.term(recipient_type) } }, :json)
    end

    # Live consent query on IYS, max 5000 recipients
    def consent_live(brand_code, recipients, type: :message, recipient_type: :individual)
      request('/consent/live/check/json',
              { consent: { brandCode: brand_code, type: Api.term(type),
                           recipientType: Api.term(recipient_type),
                           recipients: { recipient: Array(recipients) } } }, :json)
    end

    private

    def request(path, payload = {}, format = :xml)
      Request.new(path: path, payload: payload, format: format).call
    end
  end
end
