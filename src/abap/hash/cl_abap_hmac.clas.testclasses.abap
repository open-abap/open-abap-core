CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS sha1 FOR TESTING RAISING cx_static_check.
    METHODS md5 FOR TESTING RAISING cx_static_check.
    METHODS hmac_md5 FOR TESTING RAISING cx_static_check.
    METHODS sha256 FOR TESTING RAISING cx_static_check.
    METHODS char FOR TESTING RAISING cx_static_check.
    METHODS hmac_sha1_rfc2202 FOR TESTING RAISING cx_static_check.
    METHODS hmac_sha256_rfc4231 FOR TESTING RAISING cx_static_check.
    METHODS hmac_sha512_rfc4231 FOR TESTING RAISING cx_static_check.
    METHODS hmac_sha1_all_bytes FOR TESTING RAISING cx_static_check.

    METHODS all_bytes
      RETURNING
        VALUE(rv_data) TYPE xstring.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD sha1.

    DATA lv_key  TYPE xstring.
    DATA lv_data TYPE xstring.
    DATA lv_hash TYPE string.
    DATA lv_base TYPE string.

    lv_data = '112233'.

    cl_abap_hmac=>calculate_hmac_for_raw(
      EXPORTING
        if_key           = lv_key
        if_data          = lv_data
      IMPORTING
        ef_hmacstring    = lv_hash
        ef_hmacb64string = lv_base ).

    cl_abap_unit_assert=>assert_not_initial( lv_hash ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_hash
      exp = '228B3B718E92E54B02D6735B2A8AF3978CA225BE' ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_base
      exp = 'Ios7cY6S5UsC1nNbKorzl4yiJb4=' ).

  ENDMETHOD.

  METHOD md5.

    DATA lv_empty TYPE xstring.
    DATA lv_hash  TYPE xstring.

    cl_abap_hmac=>calculate_hmac_for_raw(
      EXPORTING
        if_algorithm   = 'MD5'
        if_key         = lv_empty
        if_data        = '1122'
      IMPORTING
        ef_hmacxstring = lv_hash ).

    cl_abap_unit_assert=>assert_equals(
       act = lv_hash
       exp = 'C700ED4FDB1D27055AA3FAA2C2432283' ).

  ENDMETHOD.

  METHOD sha256.

    DATA lv_empty TYPE xstring.
    DATA lv_hash  TYPE xstring.

    cl_abap_hmac=>calculate_hmac_for_raw(
      EXPORTING
        if_algorithm   = 'SHA256'
        if_key         = lv_empty
        if_data        = '1122'
      IMPORTING
        ef_hmacxstring = lv_hash ).

    cl_abap_unit_assert=>assert_equals(
       act = lv_hash
       exp = '044E2F819A4A5992C46CBCB5D18F96236DA924E27274ECB6A46F93903E272CA6' ).

  ENDMETHOD.

  METHOD hmac_md5.

    DATA lv_key  TYPE xstring.
    DATA lv_hash TYPE xstring.
    DATA lv_data TYPE xstring.

    lv_key = '1122334455'.
    lv_data = '5544332211'.

    cl_abap_hmac=>calculate_hmac_for_raw(
      EXPORTING
        if_algorithm   = 'MD5'
        if_key         = lv_key
        if_data        = lv_data
      IMPORTING
        ef_hmacxstring = lv_hash ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_hash
      exp = '96F48F411FA2DD50FE9C75C973457C69' ).

  ENDMETHOD.

  METHOD char.

    DATA lv_hash  TYPE xstring.
    DATA lv_empty TYPE xstring.

    cl_abap_hmac=>calculate_hmac_for_char(
      EXPORTING
        if_data        = |hello world|
        if_key         = lv_empty
      IMPORTING
        ef_hmacxstring = lv_hash ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_hash
      exp = '2AAE6C35C94FCFB415DBE95F408B9CE91EE846ED' ).

  ENDMETHOD.

* test case 1 of RFC 2202 and RFC 4231: key 20 bytes 0x0B, data "Hi There"
  METHOD hmac_sha1_rfc2202.

    DATA lv_hash TYPE xstring.

    cl_abap_hmac=>calculate_hmac_for_raw(
      EXPORTING
        if_algorithm   = 'SHA1'
        if_key         = '0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B'
        if_data        = '4869205468657265'
      IMPORTING
        ef_hmacxstring = lv_hash ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_hash
      exp = 'B617318655057264E28BC0B6FB378C8EF146BE00' ).

  ENDMETHOD.

  METHOD hmac_sha256_rfc4231.

    DATA lv_hash   TYPE xstring.
    DATA lv_string TYPE string.
    DATA lv_base   TYPE string.

    cl_abap_hmac=>calculate_hmac_for_raw(
      EXPORTING
        if_algorithm     = 'SHA256'
        if_key           = '0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B'
        if_data          = '4869205468657265'
      IMPORTING
        ef_hmacxstring   = lv_hash
        ef_hmacstring    = lv_string
        ef_hmacb64string = lv_base ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_hash
      exp = 'B0344C61D8DB38535CA8AFCEAF0BF12B881DC200C9833DA726E9376C2E32CFF7' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = 'B0344C61D8DB38535CA8AFCEAF0BF12B881DC200C9833DA726E9376C2E32CFF7' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_base
      exp = 'sDRMYdjbOFNcqK/OrwvxK4gdwgDJgz2nJuk3bC4yz/c=' ).

  ENDMETHOD.

  METHOD hmac_sha512_rfc4231.

    DATA lv_hash TYPE xstring.

    cl_abap_hmac=>calculate_hmac_for_raw(
      EXPORTING
        if_algorithm   = 'SHA512'
        if_key         = '0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B'
        if_data        = '4869205468657265'
      IMPORTING
        ef_hmacxstring = lv_hash ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_hash
      exp = '87AA7CDEA5EF619D4FF0B4241A1D6CB02379F4E2CE4EC2787AD0B30545E17CDEDAA833B7D6B8A702038B274EAEA3F4E4BE9D914EEB61F1702E696C203A126854' ).

  ENDMETHOD.

  METHOD all_bytes.

    DATA lv_byte TYPE x LENGTH 1.

    DO 256 TIMES.
      lv_byte = sy-index - 1.
      CONCATENATE rv_data lv_byte INTO rv_data IN BYTE MODE.
    ENDDO.

  ENDMETHOD.

* expected value from openssl dgst
  METHOD hmac_sha1_all_bytes.

    DATA lv_hash TYPE xstring.

    cl_abap_hmac=>calculate_hmac_for_raw(
      EXPORTING
        if_algorithm   = 'SHA1'
        if_key         = '0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B0B'
        if_data        = all_bytes( )
      IMPORTING
        ef_hmacxstring = lv_hash ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_hash
      exp = '3F348725C77989188BE08AEAA721064C321DBCA4' ).

  ENDMETHOD.

ENDCLASS.