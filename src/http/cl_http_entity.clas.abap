CLASS cl_http_entity DEFINITION PUBLIC CREATE PUBLIC GLOBAL FRIENDS cl_http_client.
  PUBLIC SECTION.
    INTERFACES if_http_response.
    INTERFACES if_http_request.

    ALIASES set_header_field FOR if_http_entity~set_header_field.
    ALIASES append_cdata FOR if_http_entity~append_cdata.
    ALIASES get_cdata FOR if_http_entity~get_cdata.
    ALIASES set_cdata FOR if_http_entity~set_cdata.
    ALIASES get_header_field FOR if_http_entity~get_header_field.
    ALIASES set_header_field FOR if_http_entity~set_header_field.
*  PROTECTED SECTION.
    DATA m_last_error TYPE i.
*  PRIVATE SECTION. todo
    DATA mv_status       TYPE i.
    DATA mv_reason       TYPE string.
    DATA mv_content_type TYPE string.
    DATA mv_method       TYPE string.
    DATA mv_data         TYPE xstring.
    DATA mt_headers      TYPE tihttpnvp.
    DATA mt_form_fields  TYPE tihttpnvp.
    DATA mt_cookies      TYPE if_web_http_request=>cookies.
    DATA mv_compression  TYPE i.

    METHODS cookies
      RETURNING
        VALUE(rt_cookies) TYPE if_web_http_request=>cookies.
ENDCLASS.

CLASS cl_http_entity IMPLEMENTATION.

  METHOD if_http_response~server_cache_expire_rel.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_response~server_cache_expire_default.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_response~server_cache_expire_abs.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_response~server_cache_browser_dependent.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_response~get_raw_message.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_response~copy.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_request~get_user_agent.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_request~get_uri_parameter.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_request~get_raw_message.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_request~get_form_data.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_request~get_authorization.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_request~copy.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_request~set_authorization.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~add_multipart.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~get_cookie_field.
* the value of the cookie is a list of field=value pairs separated by "&",
* with BASE64 = 1 the field values are base64 encoded
    DATA lv_value TYPE string.
    DATA lt_pairs TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lv_pair  TYPE string.
    DATA lv_name  TYPE string.

    if_http_entity~get_cookie(
      EXPORTING
        name  = cookie_name
        path  = cookie_path
      IMPORTING
        value = lv_value ).
    SPLIT lv_value AT '&' INTO TABLE lt_pairs.
    LOOP AT lt_pairs INTO lv_pair.
      SPLIT lv_pair AT '=' INTO lv_name field_value.
      IF lv_name = field_name.
        IF base64 = 1.
          field_value = cl_http_utility=>decode_base64( field_value ).
        ENDIF.
        RETURN.
      ENDIF.
    ENDLOOP.
    CLEAR field_value.
  ENDMETHOD.

  METHOD if_http_entity~set_compression.
* the option is only kept, there is nothing in the runtime that compresses
    mv_compression = options.
  ENDMETHOD.

  METHOD if_http_entity~append_cdata.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~append_cdata2.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~add_cookie_field.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~append_data.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~to_xstring.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~delete_cookie_secure.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~get_cookies.
    DATA lt_cookies TYPE if_web_http_request=>cookies.
    DATA ls_cookie  LIKE LINE OF lt_cookies.
    DATA lr_row     TYPE REF TO data.
    FIELD-SYMBOLS <lt_cookies> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <ls_row> TYPE any.

    ASSIGN cookies TO <lt_cookies>.
    CLEAR <lt_cookies>.
    lt_cookies = cookies( ).
    LOOP AT lt_cookies INTO ls_cookie.
      CREATE DATA lr_row LIKE LINE OF <lt_cookies>.
      ASSIGN lr_row->* TO <ls_row>.
      MOVE-CORRESPONDING ls_cookie TO <ls_row>.
      APPEND <ls_row> TO <lt_cookies>.
    ENDLOOP.
  ENDMETHOD.

  METHOD cookies.
* the cookies sent with a request, from the "Cookie" header, followed by
* the cookies set with SET_COOKIE
    DATA lt_pairs  TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lv_pair   TYPE string.
    DATA ls_cookie LIKE LINE OF rt_cookies.

    SPLIT if_http_entity~get_header_field( 'cookie' ) AT ';' INTO TABLE lt_pairs.
    LOOP AT lt_pairs INTO lv_pair.
      CLEAR ls_cookie.
      SPLIT lv_pair AT '=' INTO ls_cookie-name ls_cookie-value.
      CONDENSE ls_cookie-name.
      IF ls_cookie-name IS INITIAL.
        CONTINUE.
      ENDIF.
      APPEND ls_cookie TO rt_cookies.
    ENDLOOP.
    APPEND LINES OF mt_cookies TO rt_cookies.
  ENDMETHOD.

  METHOD if_http_entity~delete_form_field.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~delete_form_field_secure.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~get_cookie.
    DATA lt_cookies TYPE if_web_http_request=>cookies.
    DATA ls_cookie  LIKE LINE OF lt_cookies.

    CLEAR: value, domain, expires, secure.
    lt_cookies = cookies( ).
    LOOP AT lt_cookies INTO ls_cookie WHERE name = name.
      IF path IS NOT INITIAL AND ls_cookie-path <> path.
        CONTINUE.
      ENDIF.
      value = ls_cookie-value.
      domain = ls_cookie-domain.
      expires = ls_cookie-expires.
      secure = ls_cookie-secure.
      RETURN.
    ENDLOOP.
  ENDMETHOD.

  METHOD if_http_entity~get_data_length.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~from_xstring.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~get_form_field_cs.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~get_last_error.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~delete_header_field.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~delete_header_field_secure.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~delete_cookie.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~set_header_fields.
* todo, does this method clear the existing fields?
    DATA ls_field LIKE LINE OF fields.
    LOOP AT fields INTO ls_field.
      if_http_entity~set_header_field(
        name  = ls_field-name
        value = ls_field-value ).
    ENDLOOP.
  ENDMETHOD.

  METHOD if_http_entity~suppress_content_type.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~set_formfield_encoding.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~set_cookie.
    DATA ls_cookie LIKE LINE OF mt_cookies.

    DELETE mt_cookies WHERE name = name AND path = path.
    ls_cookie-name = name.
    ls_cookie-path = path.
    ls_cookie-value = value.
    ls_cookie-domain = domain.
    ls_cookie-expires = expires.
    ls_cookie-secure = secure.
    APPEND ls_cookie TO mt_cookies.
  ENDMETHOD.

  METHOD if_http_entity~get_version.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~get_serialized_message_length.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~get_header_field.
    DATA ls_header LIKE LINE OF mt_headers.
    READ TABLE mt_headers WITH KEY name = to_lower( name ) INTO ls_header.
    IF sy-subrc = 0.
      value = ls_header-value.
    ENDIF.
  ENDMETHOD.

  METHOD if_http_entity~get_header_fields.
    fields = mt_headers.
  ENDMETHOD.

  METHOD if_http_response~get_status.
    code = mv_status.
    reason = mv_reason.
  ENDMETHOD.

  METHOD if_http_entity~get_cdata.
    cl_abap_conv_in_ce=>create( encoding = 'UTF-8' )->convert(
      EXPORTING input = mv_data
      IMPORTING data  = data ).
  ENDMETHOD.

  METHOD if_http_response~set_status.
    mv_status = code.
    mv_reason = reason.
  ENDMETHOD.

  METHOD if_http_entity~set_cdata.
    cl_abap_conv_out_ce=>create( encoding = 'UTF-8' )->convert(
      EXPORTING data   = data
      IMPORTING buffer = mv_data ).
  ENDMETHOD.

  METHOD if_http_entity~get_content_type.
    content_type = if_http_entity~get_header_field( 'content-type' ).
  ENDMETHOD.

  METHOD if_http_entity~set_content_type.
    if_http_entity~set_header_field(
      name  = 'content-type'
      value = content_type ).
  ENDMETHOD.

  METHOD if_http_entity~get_data.
    data = mv_data.
  ENDMETHOD.

  METHOD if_http_entity~set_data.
    mv_data = data.
  ENDMETHOD.

  METHOD if_http_response~delete_cookie_at_client.
    ASSERT 2 = 'todo'.
  ENDMETHOD.

  METHOD if_http_response~redirect.
    ASSERT 2 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~num_multiparts.
* todo
    num = 0.
  ENDMETHOD.

  METHOD if_http_entity~get_multipart.
    ASSERT 2 = 'todo'.
  ENDMETHOD.

  METHOD if_http_entity~get_form_fields_cs.
    fields = mt_form_fields.
  ENDMETHOD.

  METHOD if_http_entity~set_form_fields.
    mt_form_fields = fields.
  ENDMETHOD.

  METHOD if_http_entity~get_form_fields.
    DATA ls_field LIKE LINE OF mt_form_fields.
    LOOP AT mt_form_fields INTO ls_field.
      TRANSLATE ls_field-name TO LOWER CASE.
      APPEND ls_field TO fields.
    ENDLOOP.
  ENDMETHOD.

  METHOD if_http_entity~get_form_field.
* the name is compared case insensitively on both sides: the setters store
* the name as given, so lower casing only the name asked for made a field
* whose name is not already lower case unreachable by any spelling
    DATA ls_field LIKE LINE OF mt_form_fields.
    DATA lv_name TYPE string.
    lv_name = to_lower( name ).
    LOOP AT mt_form_fields INTO ls_field.
      IF to_lower( ls_field-name ) = lv_name.
        value = ls_field-value.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD if_http_entity~set_header_field.
    DATA ls_header LIKE LINE OF mt_headers.
    FIELD-SYMBOLS <ls_header> LIKE LINE OF mt_headers.
    READ TABLE mt_headers WITH KEY name = to_lower( name ) ASSIGNING <ls_header>.
    IF sy-subrc = 0.
      <ls_header>-value = value.
    ELSE.
      ls_header-name = to_lower( name ).
      ls_header-value = value.
      APPEND ls_header TO mt_headers.
    ENDIF.
    IF name = '~request_method'.
      if_http_request~set_method( value ).
    ENDIF.
  ENDMETHOD.

  METHOD if_http_request~set_method.
    mv_method = method.
  ENDMETHOD.

  METHOD if_http_request~get_method.
    method = mv_method.
  ENDMETHOD.

  METHOD if_http_request~set_version.
* todo,
    RETURN.
  ENDMETHOD.

  METHOD if_http_entity~set_form_field.
    DATA ls_field LIKE LINE OF mt_form_fields.
    ls_field-name = name.
    ls_field-value = value.
    APPEND ls_field TO mt_form_fields.
  ENDMETHOD.

ENDCLASS.
