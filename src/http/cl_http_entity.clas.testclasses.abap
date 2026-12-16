CLASS ltcl_form_fields DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS get_by_the_name_it_was_set FOR TESTING RAISING cx_static_check.
    METHODS get_ignoring_case FOR TESTING RAISING cx_static_check.
    METHODS get_missing FOR TESTING RAISING cx_static_check.

    METHODS entity
      IMPORTING
        iv_name          TYPE string
      RETURNING
        VALUE(ro_entity) TYPE REF TO cl_http_entity.

ENDCLASS.

CLASS ltcl_form_fields IMPLEMENTATION.

  METHOD entity.
    DATA lt_fields TYPE tihttpnvp.
    DATA ls_field  TYPE ihttpnvp.

    CREATE OBJECT ro_entity.
    ls_field-name  = iv_name.
    ls_field-value = 'X'.
    APPEND ls_field TO lt_fields.
    ro_entity->if_http_entity~set_form_fields( lt_fields ).
  ENDMETHOD.

  METHOD get_by_the_name_it_was_set.
* the setters store the name as given, so a name that is not already lower
* case has to be readable by the name it was set with
    DATA lo_entity TYPE REF TO cl_http_entity.
    lo_entity = entity( 'f_STATUS' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_entity->if_http_entity~get_form_field( 'f_STATUS' )
      exp = 'X' ).
  ENDMETHOD.

  METHOD get_ignoring_case.
    DATA lo_entity TYPE REF TO cl_http_entity.
    lo_entity = entity( 'f_STATUS' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_entity->if_http_entity~get_form_field( 'f_status' )
      exp = 'X' ).
  ENDMETHOD.

  METHOD get_missing.
    DATA lo_entity TYPE REF TO cl_http_entity.
    lo_entity = entity( 'f_STATUS' ).
    cl_abap_unit_assert=>assert_initial( lo_entity->if_http_entity~get_form_field( 'nope' ) ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_cookies DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS get_cookies_from_header FOR TESTING RAISING cx_static_check.
    METHODS get_cookies_set FOR TESTING RAISING cx_static_check.
    METHODS get_cookie_from_header FOR TESTING RAISING cx_static_check.
    METHODS get_cookie_missing FOR TESTING RAISING cx_static_check.
    METHODS set_cookie_replaces FOR TESTING RAISING cx_static_check.
    METHODS get_cookie_field FOR TESTING RAISING cx_static_check.
    METHODS get_cookie_field_base64 FOR TESTING RAISING cx_static_check.
    METHODS set_compression FOR TESTING RAISING cx_static_check.

    METHODS request
      RETURNING
        VALUE(ro_entity) TYPE REF TO cl_http_entity.

ENDCLASS.

CLASS ltcl_cookies IMPLEMENTATION.

  METHOD request.
    CREATE OBJECT ro_entity.
    ro_entity->if_http_entity~set_header_field(
      name  = 'Cookie'
      value = 'sap-contextid=SID%3aANON%3d; other=a=b;  third=' ).
  ENDMETHOD.

  METHOD get_cookies_from_header.
    DATA lt_cookies TYPE if_web_http_request=>cookies.
    DATA ls_cookie  LIKE LINE OF lt_cookies.

    request( )->if_http_entity~get_cookies( CHANGING cookies = lt_cookies ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( lt_cookies )
      exp = 3 ).
    READ TABLE lt_cookies INDEX 1 INTO ls_cookie.
    cl_abap_unit_assert=>assert_equals(
      act = ls_cookie-name
      exp = 'sap-contextid' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_cookie-value
      exp = 'SID%3aANON%3d' ).
    READ TABLE lt_cookies INDEX 2 INTO ls_cookie.
    cl_abap_unit_assert=>assert_equals(
      act = ls_cookie-name
      exp = 'other' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_cookie-value
      exp = 'a=b' ).
    READ TABLE lt_cookies INDEX 3 INTO ls_cookie.
    cl_abap_unit_assert=>assert_equals(
      act = ls_cookie-name
      exp = 'third' ).
    cl_abap_unit_assert=>assert_initial( ls_cookie-value ).
  ENDMETHOD.

  METHOD get_cookies_set.
    DATA lo_entity  TYPE REF TO cl_http_entity.
    DATA lt_cookies TYPE if_web_http_request=>cookies.
    DATA ls_cookie  LIKE LINE OF lt_cookies.

    CREATE OBJECT lo_entity.
    lo_entity->if_http_entity~set_cookie(
      name  = 'sap-contextid'
      path  = '/sap/bc'
      value = 'abc' ).
    lo_entity->if_http_entity~get_cookies( CHANGING cookies = lt_cookies ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( lt_cookies )
      exp = 1 ).
    READ TABLE lt_cookies INDEX 1 INTO ls_cookie.
    cl_abap_unit_assert=>assert_equals(
      act = ls_cookie-name
      exp = 'sap-contextid' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_cookie-path
      exp = '/sap/bc' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_cookie-value
      exp = 'abc' ).
  ENDMETHOD.

  METHOD get_cookie_from_header.
    DATA lv_value TYPE string.

    request( )->if_http_entity~get_cookie(
      EXPORTING
        name  = 'sap-contextid'
      IMPORTING
        value = lv_value ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_value
      exp = 'SID%3aANON%3d' ).
  ENDMETHOD.

  METHOD get_cookie_missing.
    DATA lv_value TYPE string.

    request( )->if_http_entity~get_cookie(
      EXPORTING
        name  = 'nope'
      IMPORTING
        value = lv_value ).

    cl_abap_unit_assert=>assert_initial( lv_value ).
  ENDMETHOD.

  METHOD set_cookie_replaces.
    DATA lo_entity  TYPE REF TO cl_http_entity.
    DATA lt_cookies TYPE if_web_http_request=>cookies.
    DATA lv_value   TYPE string.

    CREATE OBJECT lo_entity.
    lo_entity->if_http_entity~set_cookie(
      name  = 'a'
      value = '1' ).
    lo_entity->if_http_entity~set_cookie(
      name  = 'a'
      value = '2' ).
    lo_entity->if_http_entity~get_cookies( CHANGING cookies = lt_cookies ).
    lo_entity->if_http_entity~get_cookie(
      EXPORTING
        name  = 'a'
      IMPORTING
        value = lv_value ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( lt_cookies )
      exp = 1 ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_value
      exp = '2' ).
  ENDMETHOD.

  METHOD get_cookie_field.
    DATA lo_entity TYPE REF TO cl_http_entity.

    CREATE OBJECT lo_entity.
    lo_entity->if_http_entity~set_header_field(
      name  = 'cookie'
      value = 'c=f1=x&f2=y' ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_entity->if_http_entity~get_cookie_field(
        cookie_name = 'c'
        field_name  = 'f2'
        base64      = 0 )
      exp = 'y' ).
    cl_abap_unit_assert=>assert_initial( lo_entity->if_http_entity~get_cookie_field(
      cookie_name = 'c'
      field_name  = 'f3'
      base64      = 0 ) ).
  ENDMETHOD.

  METHOD get_cookie_field_base64.
    DATA lo_entity TYPE REF TO cl_http_entity.

    CREATE OBJECT lo_entity.
    lo_entity->if_http_entity~set_cookie(
      name  = 'c'
      value = 'f1=aGVsbG8=' ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_entity->if_http_entity~get_cookie_field(
        cookie_name = 'c'
        field_name  = 'f1' )
      exp = 'hello' ).
  ENDMETHOD.

  METHOD set_compression.
    DATA lo_entity TYPE REF TO cl_http_entity.

    CREATE OBJECT lo_entity.
    lo_entity->if_http_entity~set_compression( ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_entity->mv_compression
      exp = if_http_entity=>co_compress_based_on_mime_type ).
  ENDMETHOD.

ENDCLASS.
