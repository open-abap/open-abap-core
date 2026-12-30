CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS crypt_aes_ctr128 FOR TESTING RAISING cx_static_check.
    METHODS crypt_aes_ctr256 FOR TESTING RAISING cx_static_check.
    METHODS crypt_aes_ctr128_nist FOR TESTING RAISING cx_static_check.
    METHODS crypt_aes_ctr128_carry FOR TESTING RAISING cx_static_check.
    METHODS cbc_aes128_round_trip FOR TESTING RAISING cx_static_check.
    METHODS cbc_aes256_round_trip FOR TESTING RAISING cx_static_check.
    METHODS cbc_decrypt_nist_xmlenc_pad FOR TESTING RAISING cx_static_check.
    METHODS crypt_aes_ctr128_all_bytes FOR TESTING RAISING cx_static_check.
    METHODS cbc_all_bytes_round_trip FOR TESTING RAISING cx_static_check.

    METHODS all_bytes
      RETURNING
        VALUE(rv_data) TYPE xstring.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD crypt_aes_ctr128.

    DATA lv_emptyiv TYPE xstring VALUE '00000000000000000000000000000000'.
    DATA lv_hash    TYPE xstring.
    DATA lv_key     TYPE xstring.

    lv_key = '00112233445566778899112233445566'.

    cl_sec_sxml_writer=>crypt_aes_ctr(
      EXPORTING
        input     = lv_emptyiv
        key       = lv_key
        iv        = lv_emptyiv
        algorithm = cl_sec_sxml_writer=>co_aes128_algorithm
      IMPORTING
        result    = lv_hash ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_hash
      exp = '7223C1833065A1AFB8C900B221EDE011' ).

  ENDMETHOD.

  METHOD crypt_aes_ctr256.

    DATA lv_emptyiv TYPE xstring VALUE '00000000000000000000000000000000'.
    DATA lv_hash    TYPE xstring.
    DATA lv_key     TYPE xstring.

    lv_key = '0011223344556677889911223344556600112233445566778899112233445566'.

    cl_sec_sxml_writer=>crypt_aes_ctr(
      EXPORTING
        input     = lv_emptyiv
        key       = lv_key
        iv        = lv_emptyiv
        algorithm = cl_sec_sxml_writer=>co_aes256_algorithm
      IMPORTING
        result    = lv_hash ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_hash
      exp = '130B0E50BC6E47E9888947C891C9FB9F' ).

  ENDMETHOD.

* NIST SP 800-38A, F.5.1 CTR-AES128 (in counter mode, encryption and decryption are the same operation)
  METHOD crypt_aes_ctr128_nist.

    DATA lv_result TYPE xstring.

    cl_sec_sxml_writer=>crypt_aes_ctr(
      EXPORTING
        input     = '6BC1BEE22E409F96E93D7E117393172AAE2D8A571E03AC9C9EB76FAC45AF8E5130C81C46A35CE411E5FBC1191A0A52EFF69F2445DF4F9B17AD2B417BE66C3710'
        key       = '2B7E151628AED2A6ABF7158809CF4F3C'
        iv        = 'F0F1F2F3F4F5F6F7F8F9FAFBFCFDFEFF'
        algorithm = cl_sec_sxml_writer=>co_aes128_algorithm
      IMPORTING
        result    = lv_result ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_result
      exp = '874D6191B620E3261BEF6864990DB6CE9806F66B7970FDFF8617187BB9FFFDFF5AE4DF3EDBD5D35E5B4F09020DB03EAB1E031DDA2FBE03D1792170A0F3009CEE' ).

  ENDMETHOD.

* the counter carries from the low into the high 64 bits after the first block
  METHOD crypt_aes_ctr128_carry.

    DATA lv_result TYPE xstring.

    cl_sec_sxml_writer=>crypt_aes_ctr(
      EXPORTING
        input     = '0000000000000000000000000000000000000000000000000000000000000000'
        key       = '2B7E151628AED2A6ABF7158809CF4F3C'
        iv        = '0000000000000000FFFFFFFFFFFFFFFF'
        algorithm = cl_sec_sxml_writer=>co_aes128_algorithm
      IMPORTING
        result    = lv_result ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_result
      exp = 'EF8737B783C4FA88E687EE9467073F6EDC0A3BC38609C26F6F2A63A39CF7EE93' ).

  ENDMETHOD.

  METHOD cbc_aes128_round_trip.
* the IV in front, one block of padding for 16 bytes, another IV for each call
    DATA lv_key    TYPE xstring VALUE '000102030405060708090A0B0C0D0E0F'.
    DATA lv_plain  TYPE xstring VALUE '00112233445566778899AABBCCDDEEFF'.
    DATA lv_cipher TYPE xstring.
    DATA lv_other  TYPE xstring.
    DATA lv_back   TYPE xstring.

    cl_sec_sxml_writer=>encrypt(
      EXPORTING
        plaintext  = lv_plain
        key        = lv_key
        algorithm  = cl_sec_sxml_writer=>co_aes128_algorithm
      IMPORTING
        ciphertext = lv_cipher ).
    cl_abap_unit_assert=>assert_equals(
      act = xstrlen( lv_cipher )
      exp = 48 ).

    cl_sec_sxml_writer=>decrypt(
      EXPORTING
        ciphertext = lv_cipher
        key        = lv_key
        algorithm  = cl_sec_sxml_writer=>co_aes128_algorithm
      IMPORTING
        plaintext  = lv_back ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_back
      exp = lv_plain ).

    cl_sec_sxml_writer=>encrypt(
      EXPORTING
        plaintext  = lv_plain
        key        = lv_key
        algorithm  = cl_sec_sxml_writer=>co_aes128_algorithm
      IMPORTING
        ciphertext = lv_other ).
    cl_abap_unit_assert=>assert_differs(
      act = lv_other
      exp = lv_cipher ).

  ENDMETHOD.

  METHOD cbc_aes256_round_trip.
    DATA lv_key    TYPE xstring VALUE '000102030405060708090A0B0C0D0E0F101112131415161718191A1B1C1D1E1F'.
    DATA lv_plain  TYPE xstring VALUE '74686520717569636B2062726F776E20666F78'.
    DATA lv_cipher TYPE xstring.
    DATA lv_back   TYPE xstring.

    cl_sec_sxml_writer=>encrypt(
      EXPORTING
        plaintext  = lv_plain
        key        = lv_key
        algorithm  = cl_sec_sxml_writer=>co_aes256_algorithm
      IMPORTING
        ciphertext = lv_cipher ).
    cl_abap_unit_assert=>assert_equals(
      act = xstrlen( lv_cipher )
      exp = 48 ).

    cl_sec_sxml_writer=>decrypt(
      EXPORTING
        ciphertext = lv_cipher
        key        = lv_key
        algorithm  = cl_sec_sxml_writer=>co_aes256_algorithm
      IMPORTING
        plaintext  = lv_back ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_back
      exp = lv_plain ).

  ENDMETHOD.

* NIST SP 800-38A, F.2.1 CBC-AES128 (first block), followed by a pad block of
* random bytes whose last byte is the pad length - XML Encryption padding,
* which PKCS#7 would refuse
  METHOD cbc_decrypt_nist_xmlenc_pad.
    DATA lv_key    TYPE xstring VALUE '2B7E151628AED2A6ABF7158809CF4F3C'.
    DATA lv_cipher TYPE xstring.
    DATA lv_back   TYPE xstring.

    lv_cipher = '000102030405060708090A0B0C0D0E0F7649ABAC8119B246CEE98E9B12E9197D07E0EC69BDE363ADD669B1EEDF20704E'.

    cl_sec_sxml_writer=>decrypt(
      EXPORTING
        ciphertext = lv_cipher
        key        = lv_key
        algorithm  = cl_sec_sxml_writer=>co_aes128_algorithm
      IMPORTING
        plaintext  = lv_back ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_back
      exp = '6BC1BEE22E409F96E93D7E117393172A' ).

  ENDMETHOD.

  METHOD all_bytes.

    DATA lv_byte TYPE x LENGTH 1.

    DO 256 TIMES.
      lv_byte = sy-index - 1.
      CONCATENATE rv_data lv_byte INTO rv_data IN BYTE MODE.
    ENDDO.

  ENDMETHOD.

* expected value from openssl enc -d -aes-128-ctr, piped to sha256sum
  METHOD crypt_aes_ctr128_all_bytes.

    DATA lv_result TYPE xstring.
    DATA lv_hash   TYPE xstring.

    cl_sec_sxml_writer=>crypt_aes_ctr(
      EXPORTING
        input     = all_bytes( )
        key       = '000102030405060708090A0B0C0D0E0F'
        iv        = 'F0F1F2F3F4F5F6F7F8F9FAFBFCFDFEFF'
        algorithm = cl_sec_sxml_writer=>co_aes128_algorithm
      IMPORTING
        result    = lv_result ).

    cl_abap_message_digest=>calculate_hash_for_raw(
      EXPORTING
        if_algorithm   = 'SHA256'
        if_data        = lv_result
      IMPORTING
        ef_hashxstring = lv_hash ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_hash
      exp = '246956EBC3F041AB7CBD0D837D226B52DB7883E3C121B5748E37FB68CDFFB444' ).

  ENDMETHOD.

  METHOD cbc_all_bytes_round_trip.

    DATA lv_cipher TYPE xstring.
    DATA lv_plain  TYPE xstring.

    cl_sec_sxml_writer=>encrypt(
      EXPORTING
        plaintext  = all_bytes( )
        key        = '000102030405060708090A0B0C0D0E0F'
        algorithm  = cl_sec_sxml_writer=>co_aes128_algorithm
      IMPORTING
        ciphertext = lv_cipher ).

    cl_sec_sxml_writer=>decrypt(
      EXPORTING
        ciphertext = lv_cipher
        key        = '000102030405060708090A0B0C0D0E0F'
        algorithm  = cl_sec_sxml_writer=>co_aes128_algorithm
      IMPORTING
        plaintext  = lv_plain ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_plain
      exp = all_bytes( ) ).

  ENDMETHOD.

ENDCLASS.