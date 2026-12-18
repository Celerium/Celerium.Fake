# Reference data for the Faker API (https://fakerapi.it/api/v2)
#
# Values are taken from the Faker API documentation (https://fakerapi.it/#docs) & were verified against the live service
# They are used for tab completion & by Get-FakeLocale & Get-FakeCustomFieldType, they are NOT a complete list
# of what the Faker API supports. The Faker API can add locales & custom field types at any time

@{

    # https://fakerapi.it/#params_locale - An unknown locale is ignored by the Faker API & en_US is used instead
    Locales = @(
        'ar_EG', 'ar_JO', 'ar_SA', 'at_AT', 'bg_BG', 'bn_BD', 'cs_CZ', 'da_DK', 'de_AT', 'de_CH', 'de_DE', 'el_CY',
        'el_GR', 'en_AU', 'en_CA', 'en_GB', 'en_HK', 'en_IN', 'en_NG', 'en_NZ', 'en_PH', 'en_SG', 'en_UG', 'en_US',
        'en_ZA', 'es_AR', 'es_ES', 'es_PE', 'es_VE', 'et_EE', 'fa_IR', 'fi_FI', 'fr_BE', 'fr_CA', 'fr_CH', 'fr_FR',
        'he_IL', 'hr_HR', 'hu_HU', 'hy_AM', 'id_ID', 'is_IS', 'it_CH', 'it_IT', 'ja_JP', 'ka_GE', 'kk_KZ', 'ko_KR',
        'lt_LT', 'lv_LV', 'me_ME', 'mn_MN', 'ms_MY', 'nb_NO', 'ne_NP', 'nl_BE', 'nl_NL', 'pl_PL', 'pt_BR', 'pt_PT',
        'ro_MD', 'ro_RO', 'ru_RU', 'sk_SK', 'sl_SI', 'sr_Cyrl_RS', 'sr_Latn_RS', 'sr_RS', 'sv_SE', 'th_TH', 'tr_TR',
        'uk_UA', 'vi_VN', 'zh_CN', 'zh_TW'
    )

    # https://fakerapi.it/#resources (Custom) & the 30 August 2024 release notes
    # An unknown field type returns null, & some unknown field types return a 500 server error
    CustomFieldTypes = @(
        @{ Name = 'boolean';         Alias = '';                Example = 'true' }
        @{ Name = 'boolean_digit';   Alias = '';                Example = '0' }
        @{ Name = 'buildingNumber';  Alias = 'building_number'; Example = '53187' }
        @{ Name = 'card_expiration'; Alias = '';                Example = '02/25' }
        @{ Name = 'card_number';     Alias = '';                Example = '4556082033886662' }
        @{ Name = 'card_type';       Alias = '';                Example = 'Visa' }
        @{ Name = 'city';            Alias = '';                Example = 'Priceborough' }
        @{ Name = 'color';           Alias = '';                Example = '#c615be' }
        @{ Name = 'companyEmail';    Alias = 'company_email';   Example = 'camille.ortiz@wiza.com' }
        @{ Name = 'company_name';    Alias = '';                Example = 'Schmitt, Gutmann and Bahringer' }
        @{ Name = 'counter';         Alias = '';                Example = '8' }
        @{ Name = 'country';         Alias = '';                Example = 'Tonga' }
        @{ Name = 'countryCode';     Alias = 'country_code';    Example = 'BO' }
        @{ Name = 'currencyCode';    Alias = 'currency_code';   Example = 'BTN' }
        @{ Name = 'date';            Alias = '';                Example = '1971-11-13' }
        @{ Name = 'dateTime';        Alias = 'date_time';       Example = '{"date":"2002-11-10 13:45:33.000000","timezone_type":3,"timezone":"UTC"}' }
        @{ Name = 'domainName';      Alias = 'domain_name';     Example = 'haley.com' }
        @{ Name = 'ean';             Alias = '';                Example = '7532778771811' }
        @{ Name = 'email';           Alias = '';                Example = 'unique67@swift.biz' }
        @{ Name = 'emoji';           Alias = '';                Example = '(a single emoji character)' }
        @{ Name = 'fileExtension';   Alias = 'file_extension';  Example = 'xpm' }
        @{ Name = 'firstName';       Alias = 'first_name';      Example = 'Jakob' }
        @{ Name = 'freeEmail';       Alias = 'free_email';      Example = 'rosenbaum.ludwig@hotmail.com' }
        @{ Name = 'html';            Alias = '';                Example = '<html><head><title>Vel id omnis.</title></head>...</html>' }
        @{ Name = 'iban';            Alias = '';                Example = 'BH66PKCYNOBELQ6DST88GJ' }
        @{ Name = 'image';           Alias = '';                Example = 'http://placeimg.com/640/480/any' }
        @{ Name = 'ip';              Alias = '';                Example = '12.153.19.163' }
        @{ Name = 'isbn';            Alias = '';                Example = '9796301972658' }
        @{ Name = 'lastName';        Alias = 'last_name';       Example = 'Fritsch' }
        @{ Name = 'latitude';        Alias = '';                Example = '-35.512254' }
        @{ Name = 'locale';          Alias = '';                Example = 'gl_ES' }
        @{ Name = 'longText';        Alias = 'long_text';       Example = 'No accounting for tastes! Sing her "Turtle Soup," will you...' }
        @{ Name = 'longitude';       Alias = '';                Example = '14.42684' }
        @{ Name = 'macAddress';      Alias = 'mac_address';     Example = '52:96:4E:2C:E8:C8' }
        @{ Name = 'md5';             Alias = '';                Example = '611479740c1361e6ad72ba1550b65d8e' }
        @{ Name = 'mimeType';        Alias = 'mime_type';       Example = 'audio/x-wav' }
        @{ Name = 'name';            Alias = '';                Example = 'Abigale Bode' }
        @{ Name = 'null';            Alias = '';                Example = 'null' }
        @{ Name = 'number';          Alias = '';                Example = '71306343' }
        @{ Name = 'paragraph';       Alias = '';                Example = 'Ea cumque nesciunt necessitatibus repellat.' }
        @{ Name = 'password';        Alias = '';                Example = 'wz~?2W;KWYMqa' }
        @{ Name = 'phone';           Alias = '';                Example = '+1151949349100' }
        @{ Name = 'pokemon';         Alias = '';                Example = 'Prinplup' }
        @{ Name = 'postcode';        Alias = '';                Example = '20687' }
        @{ Name = 'sentence';        Alias = '';                Example = 'Est sunt porro hic reiciendis.' }
        @{ Name = 'sha256';          Alias = '';                Example = '9b8bf4792b9c32006ff6a4dbd7d6aab79619734543769caf24f2041d485cdfd1' }
        @{ Name = 'slug';            Alias = '';                Example = 'quisquam-voluptate-quia-unde' }
        @{ Name = 'state';           Alias = '';                Example = 'Pennsylvania' }
        @{ Name = 'streetAddress';   Alias = 'street_address';  Example = '6153 Gabe Forest Suite 236' }
        @{ Name = 'streetName';      Alias = 'street_name';     Example = 'Una Shoal' }
        @{ Name = 'text';            Alias = '';                Example = 'Hatter. He won''t stand beating.' }
        @{ Name = 'timeZone';        Alias = '';                Example = 'Asia/Amman' }
        @{ Name = 'tld';             Alias = '';                Example = 'com' }
        @{ Name = 'unixTime';        Alias = 'unix_time';       Example = '989258832' }
        @{ Name = 'upc';             Alias = '';                Example = '677703563138' }
        @{ Name = 'url';             Alias = '';                Example = 'http://west.com/doloribus-eos-provident' }
        @{ Name = 'userAgent';       Alias = 'user_agent';      Example = 'Mozilla/5.0 (compatible; MSIE 6.0; Windows CE; Trident/5.0)' }
        @{ Name = 'userName';        Alias = '';                Example = 'kathlyn25' }
        @{ Name = 'uuid';            Alias = '';                Example = '18a374fa-4e69-3c4e-86da-ebc71870b594' }
        @{ Name = 'vat';             Alias = '';                Example = '0276969273' }
        @{ Name = 'website';         Alias = '';                Example = 'stark.com' }
        @{ Name = 'word';            Alias = '';                Example = 'velit' }
    )

}
