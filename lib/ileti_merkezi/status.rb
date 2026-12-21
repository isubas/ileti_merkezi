# frozen_string_literal: true

module IletiMerkezi
  # Status
  class Status
    CODES = {
      110 => { type: :info, message: 'Mesaj gönderiliyor' },
      111 => { type: :info, message: 'Mesaj gönderildi' },
      112 => { type: :error, message: 'Mesaj gönderilemedi' },
      113 => { type: :info, message: 'Siparişin gönderimi devam ediyor' },
      114 => { type: :info, message: 'Siparişin gönderimi tamamlandı' },
      115 => { type: :info, message: 'Sipariş gönderilemedi' },
      200 => { type: :info, message: 'İşlem başarılı' },
      400 => { type: :error, message: 'İstek çözümlenemedi' },
      401 => { type: :error, message: 'Üyelik bilgileri hatalı' },
      402 => { type: :error, message: 'Bakiye yetersiz' },
      404 => { type: :error, message: 'API istek yapılan yönteme sahip değil' },
      422 => { type: :error, message: 'İstek içerisindeki değerler doğrulanamadı' },
      450 => { type: :error, message: 'Gönderilen başlık kullanıma uygun değil' },
      451 => { type: :error, message: 'Tekrar eden sipariş' },
      452 => { type: :error, message: 'Mesaj alıcıları hatalı' },
      453 => { type: :error, message: 'Sipariş boyutu aşıldı' },
      454 => { type: :error, message: 'Mesaj metni boş' },
      455 => { type: :error, message: 'Sipariş bulunamadı' },
      456 => { type: :info, message: 'Sipariş gönderim tarihi henüz gelmedi' },
      457 => { type: :error, message: 'Mesaj gönderim tarihinin formatı hatalı' },
      458 => { type: :error, message: 'Tarih aralığı hatalı' },
      459 => { type: :error, message: 'Başlık kısmı boş olamaz' },
      460 => { type: :error,
               message: 'Başlık 11 karakterden fazla olmamalı ve Türkçe karakter içermemelidir' },
      461 => { type: :error, message: 'Grup adını boş bırakamazsınız' },
      462 => { type: :error, message: 'Grup id alanını boş bırakamazsınız' },
      463 => { type: :error, message: 'Böyle bir grup bulunamadı' },
      464 => { type: :error, message: 'Page değeri 1 den başlamalı' },
      465 => { type: :error, message: 'Kişi bulunamadı' },
      466 => { type: :error, message: 'Hatalı numara' },
      467 => { type: :error, message: 'Evrak bilgisi eksik' },
      468 => { type: :error,
               message: 'IYS üzerinden sorgulama yapılıp, yapılmayacağını ayarlamalısınız' },
      469 => { type: :error, message: 'IYS listenizi seçmelisiniz, BIREYSEL veya TACIR' },
      470 => { type: :error, message: 'IYS kodunuzu ayarlamalısınız' },
      471 => { type: :error, message: 'Arama terimi en az 3 karakter olmalıdır' },
      472 => { type: :error,
               message: 'Ad, soyad, cep telefonu, email alanlarından en az biri dolu olmalıdır' },
      473 => { type: :error, message: 'Özel alan bulunamadı' },
      475 => { type: :error, message: 'Alıcı sayısı 5000 kişiyi geçemez' },
      503 => { type: :error, message: 'Sunucu geçici olarak servis dışı' }
    }.freeze

    attr_reader :code, :type, :message

    def initialize(options = {})
      @code    = options[:code].to_i
      @type    = options[:type]
      @message = options[:message]
    end

    def self.find(code)
      value = CODES[code.to_i] || {}
      new(value.merge(code: code))
    end

    def error?
      type == :error
    end

    def info?
      type == :info
    end

    def success?
      info?
    end
  end
end
