[![Maintainability](https://api.codeclimate.com/v1/badges/b427c95759e1dca1e3dc/maintainability)](https://codeclimate.com/github/isubas/ileti_merkezi/maintainability)
[![Test](https://github.com/isubas/ileti_merkezi/actions/workflows/test.yml/badge.svg)](https://github.com/isubas/ileti_merkezi/actions/workflows/test.yml)

# IletiMerkezi
iletimerkezi.com API'lerini kullanarak toplu sms gönderme ve raporlama
işlemlerini yapabilmek için hazırlanan Ruby istemcisidir.

- API dokümanı: https://www.toplusmsapi.com
- Desteklenen Ruby sürümleri: 2.4 - 4.0
- Sürüm notları: [CHANGELOG.md](CHANGELOG.md) (1.x'ten geçiş için 2.0.0 notlarına bakınız)

## Kurulum

Bu satırı Gemfile dosyasına ekleyin.

```ruby
gem 'ileti_merkezi'
```

Ardından aşağıdaki komutu çalıştırın:

    $ bundle

Veya kendiniz aşağıdaki komut ile sisteme kurabilirsiniz:

    $ gem install ileti_merkezi

## Kullanım

### Yapılandırma

Rails uygulamanızda `config/initializers/ileti_merkezi_configure.rb` dosyası oluşturarak
aşağıdaki kodları içerisine yapıştırınız.

Eğer kimlik doğrulama işlemini kullanıcı adı ve parola üzerinden yapmak istiyorsanız username ve password bilgilerini,
token tabanlı yapmak istiyorsanız public_key ve secret_key bilgilerini doldurmanız gerekmektedir.

Bu dört alanda doldurulmuş ise sistem token tabanlı doğrulama yapacaktır.

public ve secret key bilgilerini iletimerkezi panelinde Ayarlar bölümünden oluşturabilirsiniz.
Ayrıca https://panel.iletimerkezi.com/settings/security/access sayfasından "API kullanımına izin ver" seçeneği açık olmalıdır.

```ruby
IletiMerkezi.configure do |config|
  # Default: https://api.iletimerkezi.com/v1
  # Test ortamında kendi sunucunuzu verebilirsiniz: 'http://localhost:3000/v1'
  # (config.endpoint ile aynıdır)
  config.api_url           = 'https://api.iletimerkezi.com/v1'
  config.sender            = 'FOO'
  # opsiyonel
  config.request_overrides = {
    use_ssl: true, # default: api_url https ise true
    verify_mode: OpenSSL::SSL::VERIFY_PEER,
    read_timeout: 30, # default 30
    open_timeout: 30 # default 30
  }
  # Kimlik Doğrulama: username ve password
  config.username = 'username'
  config.password = 'password'
  # Kimlik Doğrulama: token tabanlı
  config.public_key = 'public_key'
  config.secret_key = 'secret_key'
end
```

Veya

- Ortam değişkeleri ile yapılandırabilirsiniz. bknz: .env

```ruby
IM_API_URL = 'https://api.iletimerkezi.com/v1' # veya IM_ENDPOINT, Default: https://api.iletimerkezi.com/v1
# Kimlik Doğrulama: username ve password
IM_USERNAME = 'username'
IM_PASSWORD = 'password'
# Kimlik Doğrulama: token tabanlı
IM_PUBLIC_KEY = 'public_key'
IM_SECRET_KEY = 'secret_key'

IM_SENDER = 'SENDER'
```

### SMS Gönderme

#### Tek Mesaj - Çoklu Alıcı

```ruby

  args = {
    send_datetime: '15/01/2017 12:00', # Opsiyonel
    sender: 'TEST', # Opsiyonel
    # Opsiyonel. Mesaj ticari içerikli mi? true ise izinler İYS'den sorgulanır (default: false)
    commercial: true,
    # Opsiyonel. İYS listesi: :individual (Bireysel, default) veya :merchant (Tacir)
    iys_list: :individual,
    phones: ['0555 555 00 01', '0555 555 00 02'],
    text: 'Test Mesajı'
  }

  # return IletiMerkezi::Response
  response = IletiMerkezi.send(args)
  # veya
  sms      = IletiMerkezi::Sms.new(args)
  response = sms.send

  response.code # return 200
  response.body # http raw body (JSON)
  response.message # return status message
  response.error? # return true or false
  response.to_h
  # return hash
  {
    :status => {
      :code => "200",
      :message => "İşlem başarılı"
    },
    :order => {
      :id => "order_id"
    }
  }
```

#### Çoklu Mesaj - Çoklu Alıcı

```ruby
  args = {
    send_datetime: '15/01/2017 12:00', # Opsiyonel
    sender: 'TEST', # Opsiyonel
    messages: [
      {
        text: 'Test Mesajı Bir',
        phones: ['0555 555 00 01', '0555 555 00 02'],
      },
      {
        text: 'Test Mesajı İki',
        phones: ['0555 555 00 03', '0555 555 00 04'],
      }
    ]
  }

  # return IletiMerkezi::Response
  response = IletiMerkezi.send(args)
  # veya
  sms      = IletiMerkezi::Sms.new(args)
  response = sms.send

  response.code # return 200
  response.body # http raw body (JSON)
  response.message # return status message
  response.error? # return true or false
  response.to_h
  # return hash
  {
    :status => {
      :code => "200",
      :message => "İşlem başarılı"
    },
    :order => {
      :id => "order_id"
    }
  }
```

### Zamanlamış SMS Gönderim İptali

- **Not**: Yalnız gelecek ki bir zamanda gönderilecek sms siparişleri iptal edilebilir.

```ruby
  # return IletiMerkezi::Response
  response = IletiMerkezi.cancel(order_id)
  # veya
  cancel   = IletiMerkezi::Cancel.new(order_id)
  response = cancel.confirm

  response.code # return 200
  response.body # http raw body (JSON)
  response.message # return status message
  response.error? # return true or false
  response.to_h
  # return hash
  {
    :status => {
      :code => "200",
      :message => "İşlem başarılı"
    }
  }

```

#### Bakiye Sorgulama

```ruby
  # return IletiMerkezi::Response
  response = IletiMerkezi.balance

  response.code # return 200
  response.body # http raw body (JSON)
  response.message # return status message
  response.error? # return true or false
  response.to_h
  # return
  {
    :status => {
      :code => "200",
      :message => "İşlem başarılı"
    },
    :balance => {
      :amount => "1",
      :sms => "238760"
    }
  }
```

### SMS Sipariş Raporlama

#### Ek Bilgi:

  - **page**: zorunlu değildir. Bir siparişteki alıcı sayısı row_count(1000)'den fazla
             ise page parametresi kullanılarak diğer rapor sayfaları için istek yapılabilir.
  - **row_count**: Bir sayfada göntülenecek rapor sayısı

```ruby
  # return IletiMerkezi::Response
  response = IletiMerkezi.report(order_id, page: 1, row_count: 1000) # defaults: (page: 1, row_count: 1000)
  # veya
  report   = IletiMerkezi::Report.new(order_id, page: 1, row_count: 1000)
  response = report.query

  response.code # return 200
  response.body # http raw body (JSON)
  response.message # return status message
  response.error? # return true or false
  response.to_h
  # return hash
  {
    :status => {
      :code => "200",
      :message =>"İşlem başarılı"
    },
    :order => {
      :id => "order_id",
      :status => "114",
      :total => "1",
      :delivered => "1",
      :undelivered => nil,
      :waiting => nil,
      :submitAt => "2018-01-16 15:08:37",
      :sendAt => "2018-01-16 15:08:00",
      :sender => "OMU UZEM",
      :price => "1",
      :status => "114",
      :message => [
        { :number=>"+9055XXXXXXXX", :status=>"111" },
        { :number=>"+9055XXXXXXXX", :status=>"111" }
      ]
    }
  }
```

### Servis Durumu

```ruby
  IletiMerkezi.status # return true or false
```

### Hesap Bilgileri

**Not:** Eski (dokümante edilmeyen) servisi kullanır: kullanıcı adı ve parola gerekir, `api_url` ayarını dikkate almaz.

```ruby
  IletiMerkezi.info
```

### Diğer API İşlemleri

Aşağıdaki metodların tamamı `IletiMerkezi::Response` döndürür (`response.to_h` ile hash'e çevrilir).
Tüm istekler servislerin JSON adreslerine (`.../json`) POST ile gönderilir.
Parametre detayları için: https://www.toplusmsapi.com

```ruby
  # SMS
  IletiMerkezi.senders                                   # onaylı başlıklar
  IletiMerkezi.reports('2024-09-01', '2024-09-27', page: 1) # sipariş özetleri
  IletiMerkezi.inbox(page: 1, row_count: 30, filter: { start: '2026-08-01 00:00:00', end: '2026-08-17 23:59:59' })

  # Numara engelleme
  IletiMerkezi.blacklist(page: 1, row_count: 1000)
  IletiMerkezi.blacklist_add('+90505xxxxxxx')
  IletiMerkezi.blacklist_delete('+90505xxxxxxx')

  # Rehber - gruplar
  IletiMerkezi.groups
  IletiMerkezi.group(5)
  IletiMerkezi.group_add('Grup', parent: nil)
  IletiMerkezi.group_edit(5, name: 'Yeni Ad')
  IletiMerkezi.group_delete(5)
  IletiMerkezi.group_contacts(5, page: 1, row_count: 1000)

  # Rehber - kişiler
  IletiMerkezi.contact(9)
  IletiMerkezi.contact_add(
    name: 'Ad', surname: 'Soyad', email: 'a@b.c', gsm: '+90505xxxxxxx',
    custom_fields: { custom_field: [{ id: 1, value: 'x' }] },
    groups: { id: [7, 12] }
  )
  IletiMerkezi.contact_edit(9, name: 'Yeni Ad')
  IletiMerkezi.contact_delete(9)
  IletiMerkezi.contacts_search('ara', page: 1, row_count: 1000)

  # İzin (İYS)
  # Değerler: recipient_type :individual | :merchant, type :message | :email | :call,
  #           status :approved | :rejected (API'nin Türkçe değerleri de olduğu gibi kabul edilir)
  IletiMerkezi.consent_add(696422, [{
    recipient: '+90505xxxxxxx', recipient_type: :individual, source: 'HS_WEB',
    status: :approved, type: :message, consent_date: '2026-01-07 23:50:00'
  }])
  IletiMerkezi.consent(696422, '+90505xxxxxxx', type: :message, recipient_type: :individual)
  IletiMerkezi.consent_live(696422, ['+90505xxxxxxx'], type: :message, recipient_type: :individual)
```

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/isubas/ileti_merkezi.
This project is intended to be a safe, welcoming space for collaboration,
and contributors are expected to adhere to the
[Contributor Covenant](http://contributor-covenant.org) code of conduct.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the IletiMerkezi project’s codebases, issue trackers,
chat rooms and mailing lists is expected to follow the
[code of conduct](https://github.com/isubas/ileti_merkezi/blob/master/CODE_OF_CONDUCT.md).
