# Changelog

## 2.0.0 - 2026-12-21

### Breaking

- Tüm istekler artık servislerin JSON adreslerine (`.../json`) POST edilir (eski `info` servisi hariç).
  `response.body` JSON döner; `response.to_h` aynı anahtarları verir ancak sayısal değerler
  string yerine sayı gelebilir (ör. `code: 200`).
- `IletiMerkezi::Account.info.to_h` artık `userInfo` sarmalı olmadan düz hash döner
  (`IletiMerkezi.info` sonucu aynıdır).
- `IletiMerkezi.senders` artık dokümante edilen `/get-sender` servisini kullanır ve
  `IletiMerkezi::Response` döndürür (önceden Hash). `IletiMerkezi::Account.senders` kaldırıldı.
- Varsayılan endpoint `https://api.iletimerkezi.com/v1` oldu (önceden `http`).
- SSL ve port artık endpoint adresinden belirlenir; `request_overrides[:use_ssl]` portu 443'e zorlamaz.
- `nil` bırakılan opsiyonel alanlar isteğe eklenmez.

### Added

- `config.api_url` / `IM_API_URL` (`endpoint` / `IM_ENDPOINT` ile aynı); test sunucuları için
  `http://host:port/...` ve özel portlu `https` adresleri çalışır.
- Yeni servisler: `reports`, `inbox`, `blacklist`, `blacklist_add`, `blacklist_delete`, `groups`,
  `group`, `group_add`, `group_edit`, `group_delete`, `group_contacts`, `contact`, `contact_add`,
  `contact_edit`, `contact_delete`, `contacts_search`, `consent_add`, `consent`, `consent_live`.
- SMS gönderiminde `commercial: true` ve `iys_list: :individual | :merchant` parametreleri
  (paneldeki "Mesaj ticari içerikli mi?" / "İYS listesi" seçimi; varsayılan ticari değil).
- İYS/izin değerleri İngilizce sembollerle verilir (`:individual`, `:merchant`, `:message`, `:email`,
  `:call`, `:approved`, `:rejected`); API'nin Türkçe değerleri de kabul edilir.
- Yeni durum kodları (422, 458-475).

### Security

- Tüm istekler varsayılan olarak HTTPS üzerinden gider (eski hesap bilgisi servisi dahil).
- `Configuration#inspect` parola ve gizli anahtarı göstermez.
- Gem yayını için RubyGems MFA zorunlu, CI izinleri salt okunur.

### Fixed

- Rapor isteğinde `row_count` yerine API'nin beklediği `rowCount` gönderilir.

### Changed

- `ox` bağımlılığı kaldırıldı; gem'in artık çalışma zamanı bağımlılığı yok.
- Ruby 2.4 - 4.0 arası test edilir; `Gemfile.lock` depodan çıkarıldı, bağımlılıklar güncellendi.
