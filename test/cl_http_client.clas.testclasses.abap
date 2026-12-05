CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL CRITICAL DURATION MEDIUM FINAL.

  PRIVATE SECTION.
    METHODS get_http_bin_host RETURNING VALUE(rv_host) TYPE string.

    METHODS basic_get_https FOR TESTING RAISING cx_static_check.
    METHODS basic_get_http FOR TESTING RAISING cx_static_check.
    METHODS basic_post FOR TESTING RAISING cx_static_check.
    METHODS post_cdata_utf8 FOR TESTING RAISING cx_static_check.
    METHODS post_data_not_utf8 FOR TESTING RAISING cx_static_check.
    METHODS basic_auth FOR TESTING RAISING cx_static_check.
    METHODS call_set_method FOR TESTING RAISING cx_static_check.
    METHODS request_header_fields FOR TESTING RAISING cx_static_check.
    METHODS default_uri FOR TESTING RAISING cx_static_check.
    METHODS query_field FOR TESTING RAISING cx_static_check.
    METHODS git FOR TESTING RAISING cx_static_check.
    METHODS get_set_request_data FOR TESTING RAISING cx_static_check.
    METHODS co_disabled FOR TESTING RAISING cx_static_check.
    METHODS request_uri_with_host FOR TESTING RAISING cx_static_check.
    METHODS default_user_agent FOR TESTING RAISING cx_static_check.
    METHODS post_content_type FOR TESTING RAISING cx_static_check.
    METHODS post_query_with_body FOR TESTING RAISING cx_static_check.
    METHODS post_query_without_body FOR TESTING RAISING cx_static_check.
    METHODS status_500 FOR TESTING RAISING cx_static_check.
    METHODS decode_gzip FOR TESTING RAISING cx_static_check.
    METHODS accepts_gzip FOR TESTING RAISING cx_static_check.
    METHODS initial_url_path_and_query FOR TESTING RAISING cx_static_check.
    METHODS connection_refused FOR TESTING RAISING cx_static_check.
    METHODS header_with_newline FOR TESTING RAISING cx_static_check.
    METHODS receive_without_send FOR TESTING RAISING cx_static_check.
    METHODS reused_client_failure FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD get_http_bin_host.
    WRITE '@KERNEL rv_host.set(process.env.HTTP_BIN_HOST || "");'.
    IF rv_host IS INITIAL.
      rv_host = |https://httpbin.org|.
    ENDIF.
  ENDMETHOD.

  METHOD initial_url_path_and_query.

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_code   TYPE i.
    DATA lv_cdata  TYPE string.

    DATA(lv_host) = get_http_bin_host( ).

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ lv_host }/anything?sap-client=123|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).

    li_client->request->set_form_field(
      name  = 'access_token'
      value = 'test-token' ).

    li_client->send( ).
    li_client->receive( ).

    li_client->response->get_status( IMPORTING code = lv_code ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_code
      exp = 200 ).

    lv_cdata = li_client->response->get_cdata( ).

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = |*"url": "{ lv_host }/anything?sap-client=123&access_token=test-token"*| ).

  ENDMETHOD.

  METHOD basic_get_https.

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_code TYPE i.
    DATA lv_cdata TYPE string.
    DATA lv_xdata TYPE xstring.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/get|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).

    li_client->propertytype_logon_popup = if_http_client=>co_disabled.

    li_client->send( ).
    li_client->receive( ).

    li_client->response->get_status( IMPORTING code = lv_code ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_code
      exp = 200 ).

    lv_cdata = li_client->response->get_cdata( ).
    cl_abap_unit_assert=>assert_not_initial( lv_cdata ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*headers*' ).

    lv_xdata = li_client->response->get_data( ).
    cl_abap_unit_assert=>assert_not_initial( lv_xdata ).

    cl_abap_unit_assert=>assert_not_initial( li_client->response->get_content_type( ) ).

    cl_abap_unit_assert=>assert_char_cp(
      act = li_client->response->get_header_field( 'content-type' )
      exp = '*application/json*' ).

  ENDMETHOD.

  METHOD basic_get_http.

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_code TYPE i.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/get|
      IMPORTING
        client = li_client ).
    li_client->send( ).
    li_client->receive( ).

    li_client->response->get_status( IMPORTING code = lv_code ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_code
      exp = 200 ).

  ENDMETHOD.

  METHOD basic_post.

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_code TYPE i.
    DATA lv_cdata TYPE string.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/post|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_method( 'POST' ).

    li_client->request->set_cdata( 'HELLO_WORLD' ).

    li_client->send( ).
    li_client->receive( ).

    li_client->response->get_status( IMPORTING code = lv_code ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_code
      exp = 200 ).

    lv_cdata = li_client->response->get_cdata( ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*HELLO_WORLD*' ).

  ENDMETHOD.

  METHOD post_cdata_utf8.
* a, e-acute, euro sign, z: 4 characters, 7 bytes of UTF-8. An ABAP 7.5x
* system sends these 7 bytes, whatever charset the content type names

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_cdata  TYPE string.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/anything|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_method( 'POST' ).
    li_client->request->set_content_type( 'text/plain; charset=iso-8859-1' ).
    li_client->request->set_cdata( cl_abap_codepage=>convert_from( CONV xstring( '61C3A9E282AC7A' ) ) ).

    li_client->send( ).
    li_client->receive( ).

    lv_cdata = li_client->response->get_cdata( ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*"Content-Length": "7"*' ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*"data": "a\u00e9\u20acz"*' ).

  ENDMETHOD.

  METHOD post_data_not_utf8.
* bytes that are not UTF-8 go out as they are

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_cdata  TYPE string.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/anything|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_method( 'POST' ).
    li_client->request->set_content_type( 'application/octet-stream' ).
    li_client->request->set_data( '61E97A' ).

    li_client->send( ).
    li_client->receive( ).

    lv_cdata = li_client->response->get_cdata( ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*"Content-Length": "3"*' ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*base64,Yel6*' ).

  ENDMETHOD.

  METHOD basic_auth.

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_code TYPE i.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/basic-auth/sdf/sdf|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).

    li_client->authenticate( username = 'sdf'
                             password = 'sdf' ).
    li_client->send( ).
    li_client->receive( ).

    li_client->response->get_status( IMPORTING code = lv_code ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_code
      exp = 200 ).

  ENDMETHOD.

  METHOD call_set_method.

    DATA li_client TYPE REF TO if_http_client.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = 'https://sdfdsfds'
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).

    li_client->request->set_method( 'GET' ).

  ENDMETHOD.

  METHOD request_header_fields.

    DATA li_client TYPE REF TO if_http_client.
    DATA fields TYPE tihttpnvp.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = 'https://dummy'
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).

    ASSERT li_client->request->get_method( ) = ''.
    ASSERT li_client->request->get_header_field( 'sdfds' ) = ''.

    li_client->authenticate( username = 'sdf'
                             password = 'sdf' ).
    ASSERT li_client->request->get_header_field( 'Authorization' ) = 'Basic c2RmOnNkZg=='.
    ASSERT li_client->request->get_header_field( 'authorizaTION' ) = 'Basic c2RmOnNkZg=='.

    li_client->request->set_header_field( name  = 'FOObar'
                                          value = '42' ).

    li_client->request->get_header_fields( CHANGING fields = fields ).
    ASSERT lines( fields ) = 3.
    READ TABLE fields WITH KEY name = '~request_uri' TRANSPORTING NO FIELDS.
    ASSERT sy-subrc = 0.
    READ TABLE fields WITH KEY name = 'authorization' TRANSPORTING NO FIELDS.
    ASSERT sy-subrc = 0.
    READ TABLE fields WITH KEY name = 'foobar' TRANSPORTING NO FIELDS.
    ASSERT sy-subrc = 0.

  ENDMETHOD.

  METHOD default_uri.

    DATA li_client TYPE REF TO if_http_client.
    DATA fields TYPE tihttpnvp.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = 'https://dummy/foo.html?moo=42'
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).

    ASSERT li_client->request->get_header_field( '~request_uri' ) = '/foo.html'.

    li_client->request->get_form_fields( CHANGING fields = fields ).
    ASSERT lines( fields ) = 1.

  ENDMETHOD.

  METHOD query_field.
    DATA li_client TYPE REF TO if_http_client.
    DATA lv_cdata TYPE string.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/get|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_form_field( name  = 'foo'
                                        value = 'bar' ).
    li_client->send( ).
    li_client->receive( ).

    lv_cdata = li_client->response->get_cdata( ).
*    WRITE '@KERNEL console.dir(lv_cdata);'.
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*"foo": "bar"*' ).
  ENDMETHOD.

  METHOD git.
    CONSTANTS lc_pack_header TYPE x LENGTH 5 VALUE '015041434B'. " side-band 1, PACK
    CONSTANTS lc_flush TYPE x LENGTH 4 VALUE '30303030'.
    DATA lv_offset TYPE i.
    DATA lv_tail TYPE x LENGTH 4.

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_code TYPE i.
    DATA lv_cdata TYPE string.
    DATA lv_str TYPE string.
    DATA lv_hex TYPE xstring.
    DATA lv_resp TYPE xstring.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = 'https://github.com'
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_header_field(
        name  = '~request_uri'
        value = '/larshp/Empty/info/refs?service=git-upload-pack' ).
    li_client->send( ).
    li_client->receive( ).
    li_client->response->get_status( IMPORTING code = lv_code ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_code
      exp = 200 ).
    lv_cdata = li_client->response->get_cdata( ).
    ASSERT lv_cdata(4) = '001e'.
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '001e*' ).

**************

    li_client->request->set_header_field(
      name  = '~request_method'
      value = 'POST' ).
    li_client->request->set_header_field(
      name  = '~request_uri'
      value = '/larshp/Empty/git-upload-pack' ).
    li_client->request->set_header_field(
      name  = 'Content-Type'
      value = 'application/x-git-upload-pack-request' ).
    li_client->request->set_header_field(
      name  = 'Accept'
      value = 'application/x-git-upload-pack-result' ).

    lv_str = |0056want f9ec23d6d935aa7dc26ee141c7b46feed9d4685e side-band-64k no-progress multi_ack\n000Ddeepen 1\n00000009done\n|.
    cl_abap_conv_out_ce=>create( encoding = 'UTF-8' )->convert(
      EXPORTING data   = lv_str
      IMPORTING buffer = lv_hex ).

    li_client->request->set_data( lv_hex ).
    li_client->send( ).
    li_client->receive( ).
    li_client->response->get_status( IMPORTING code = lv_code ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_code
      exp = 200 ).
    lv_resp = li_client->response->get_data( ).
    FIND lc_pack_header IN lv_resp IN BYTE MODE.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).

    lv_offset = xstrlen( lv_resp ) - 4.
    lv_tail = lv_resp+lv_offset(4).
    cl_abap_unit_assert=>assert_equals(
      act = lv_tail
      exp = lc_flush ).

  ENDMETHOD.

  METHOD get_set_request_data.

    DATA lv_string TYPE string.
    DATA lv_xstring TYPE xstring.
    DATA li_client TYPE REF TO if_http_client.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = 'https://github.com'
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_cdata( 'ABC' ).

    lv_string = li_client->request->get_cdata( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = 'ABC' ).

    lv_xstring = li_client->request->get_data( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_xstring
      exp = '414243' ).

    li_client->request->set_data( lv_xstring ).

    lv_xstring = li_client->request->get_data( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_xstring
      exp = '414243' ).

    lv_string = li_client->request->get_cdata( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = 'ABC' ).

  ENDMETHOD.

  METHOD co_disabled.

    cl_abap_unit_assert=>assert_equals(
      act = if_http_client=>co_disabled
      exp = 0 ).

  ENDMETHOD.

  METHOD request_uri_with_host.

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_uri TYPE string VALUE 'https://gist.github.com/larshp/e87684cbef1555b98b97d8ef44d77739'.
    DATA lv_val TYPE string.
    DATA lv_code TYPE i.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = 'https://gist.github.com'
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_header_field( name  = '~request_uri'
                                          value = lv_uri ).

    lv_val = li_client->request->get_header_field( name = '~request_uri' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_uri
      exp = lv_val ).

    li_client->send( ).
    li_client->receive( ).
    li_client->response->get_status( IMPORTING code = lv_code ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_code
      exp = 200 ).

  ENDMETHOD.

  METHOD default_user_agent.

    DATA li_client TYPE REF TO if_http_client.
    cl_http_client=>create_by_url(
      EXPORTING
        url    = 'https://api.github.com'
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    cl_abap_unit_assert=>assert_initial( li_client->request->get_header_field( name = 'user-agent' ) ).
    li_client->send( ).
    li_client->receive( ).
    cl_abap_unit_assert=>assert_not_initial( li_client->request->get_header_field( name = 'user-agent' ) ).

  ENDMETHOD.

  METHOD post_content_type.
    DATA li_client TYPE REF TO if_http_client.
    DATA lv_cdata  TYPE string.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/post|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_method( 'POST' ).
    li_client->request->set_form_field( name  = 'foo1'
                                        value = 'bar1' ).
    li_client->request->set_form_field( name  = 'foo2'
                                        value = 'bar2' ).
    li_client->request->set_content_type( 'application/x-www-form-urlencoded' ).

    li_client->send( ).
    li_client->receive( ).

    lv_cdata = li_client->response->get_cdata( ).
*    WRITE '@KERNEL console.dir(lv_cdata);'.
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*application/x-www-form-urlencoded*' ).
  ENDMETHOD.

  METHOD post_query_with_body.
* an ABAP 7.5x system keeps the body and sends the query on the request line

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_cdata  TYPE string.

    DATA(lv_host) = get_http_bin_host( ).

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ lv_host }/anything?k=v&z=1|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_method( 'POST' ).
    li_client->request->set_content_type( 'text/plain' ).
    li_client->request->set_cdata( 'BODY' ).

    li_client->send( ).
    li_client->receive( ).

    lv_cdata = li_client->response->get_cdata( ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = |*"url": "{ lv_host }/anything?k=v&z=1"*| ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*"data": "BODY"*' ).

  ENDMETHOD.

  METHOD post_query_without_body.
* an ABAP 7.5x system sends the query as the body, urlencoded, and none on the request line

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_cdata  TYPE string.

    DATA(lv_host) = get_http_bin_host( ).

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ lv_host }/anything?k=v|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_method( 'POST' ).

    li_client->send( ).
    li_client->receive( ).

    lv_cdata = li_client->response->get_cdata( ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = |*"url": "{ lv_host }/anything"*| ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*"Content-Type": "application/x-www-form-urlencoded"*' ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*"form": {*"k": "v"*' ).

  ENDMETHOD.

  METHOD status_500.

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_code TYPE i.
    DATA lv_reason TYPE string.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/status/500|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_method( 'POST' ).

    li_client->send( ).
    li_client->receive( ).

    li_client->response->get_status( IMPORTING code = lv_code reason = lv_reason ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_code
      exp = 500 ).
    cl_abap_unit_assert=>assert_not_initial( lv_reason ).

* an ABAP 7.5x system also sets these pseudo header fields on the response
    cl_abap_unit_assert=>assert_equals(
      act = li_client->response->get_header_field( '~status_code' )
      exp = '500' ).
    cl_abap_unit_assert=>assert_equals(
      act = li_client->response->get_header_field( '~status_reason' )
      exp = lv_reason ).
    cl_abap_unit_assert=>assert_char_cp(
      act = li_client->response->get_header_field( '~server_protocol' )
      exp = 'HTTP/1.+' ).

  ENDMETHOD.

  METHOD decode_gzip.

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_cdata  TYPE string.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/gzip|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_method( 'GET' ).

    li_client->send( ).
    li_client->receive( ).

    lv_cdata = li_client->response->get_cdata( ).
*    WRITE '@KERNEL console.dir(lv_cdata);'.
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*"gzipped": true*' ).

  ENDMETHOD.

  METHOD accepts_gzip.

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_cdata  TYPE string.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/headers|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_method( 'GET' ).

    li_client->send( ).
    li_client->receive( ).

    lv_cdata = li_client->response->get_cdata( ).

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_cdata
      exp = '*"Accept-Encoding": "gzip"*' ).

  ENDMETHOD.

  METHOD connection_refused.
* on an ABAP 7.5x system SEND returns 0 and RECEIVE fails with
* http_communication_failure; nothing is raised as a class-based exception

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_code   TYPE i.
    DATA lv_msg    TYPE string.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = 'http://127.0.0.1:1/nothing'
      IMPORTING
        client = li_client ).

    li_client->send(
      EXCEPTIONS
        http_communication_failure = 1
        OTHERS                     = 4 ).
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).

    li_client->receive(
      EXCEPTIONS
        http_communication_failure = 1
        OTHERS                     = 4 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).

    li_client->get_last_error( IMPORTING code = lv_code message = lv_msg ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_msg
      exp = '*ECONNREFUSED*' ).

  ENDMETHOD.

  METHOD header_with_newline.
* a request that cannot be written fails SEND on a system; RECEIVE is then an invalid state

    DATA li_client TYPE REF TO if_http_client.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/get|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->request->set_header_field(
      name  = 'x-bad'
      value = |a{ cl_abap_char_utilities=>newline }b| ).

    li_client->send(
      EXCEPTIONS
        http_communication_failure = 1
        OTHERS                     = 4 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).

    li_client->receive(
      EXCEPTIONS
        http_communication_failure = 1
        http_invalid_state         = 2
        OTHERS                     = 4 ).
    cl_abap_unit_assert=>assert_subrc( exp = 2 ).

  ENDMETHOD.

  METHOD receive_without_send.

    DATA li_client TYPE REF TO if_http_client.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/get|
      IMPORTING
        client = li_client ).

    li_client->receive(
      EXCEPTIONS
        http_communication_failure = 1
        http_invalid_state         = 2
        OTHERS                     = 4 ).
    cl_abap_unit_assert=>assert_subrc( exp = 2 ).

  ENDMETHOD.

  METHOD reused_client_failure.
* a failed request leaves no response: the status, fields and body of the one before are not kept

    DATA li_client TYPE REF TO if_http_client.
    DATA lv_code   TYPE i.

    cl_http_client=>create_by_url(
      EXPORTING
        url    = |{ get_http_bin_host( ) }/get|
        ssl_id = 'ANONYM'
      IMPORTING
        client = li_client ).
    li_client->send( ).
    li_client->receive( ).
    li_client->response->get_status( IMPORTING code = lv_code ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_code
      exp = 200 ).

    li_client->request->set_header_field(
      name  = 'x-bad'
      value = |a{ cl_abap_char_utilities=>newline }b| ).
    li_client->send(
      EXCEPTIONS
        http_communication_failure = 1
        OTHERS                     = 4 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).

    li_client->response->get_status( IMPORTING code = lv_code ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_code
      exp = 0 ).
    cl_abap_unit_assert=>assert_initial( li_client->response->get_data( ) ).
    cl_abap_unit_assert=>assert_initial( li_client->response->get_content_type( ) ).
    cl_abap_unit_assert=>assert_initial( li_client->response->get_header_field( 'content-length' ) ).
    cl_abap_unit_assert=>assert_initial( li_client->response->get_header_field( '~status_code' ) ).

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_url_parsing DEFINITION DEFERRED.
CLASS cl_http_client DEFINITION LOCAL FRIENDS ltcl_url_parsing.

CLASS ltcl_url_parsing DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PRIVATE SECTION.
    METHODS parses_url_components FOR TESTING RAISING cx_static_check.
    METHODS authenticate_non_ascii FOR TESTING RAISING cx_static_check.
    METHODS escape_url FOR TESTING RAISING cx_static_check.
    METHODS create_abs_url FOR TESTING RAISING cx_static_check.
    METHODS create_abs_url_request_uri FOR TESTING RAISING cx_static_check.
    METHODS abs_url
      IMPORTING
        url        TYPE string
        path       TYPE string OPTIONAL
      RETURNING
        VALUE(abs) TYPE string.
ENDCLASS.

CLASS ltcl_url_parsing IMPLEMENTATION.

  METHOD abs_url.
    DATA li_client TYPE REF TO if_http_client.
    cl_http_client=>create_by_url(
      EXPORTING
        url    = url
      IMPORTING
        client = li_client ).
    abs = li_client->create_abs_url( path ).
  ENDMETHOD.

  METHOD escape_url.
    cl_abap_unit_assert=>assert_equals(
      act = cl_http_client=>if_http_client~escape_url( `a b/~(x)` )
      exp = `a%20b%2f%7e(x)` ).
  ENDMETHOD.

  METHOD create_abs_url.
* scheme in lower case, the port always given, no user information, no query
    cl_abap_unit_assert=>assert_equals(
      act = abs_url( `http://example.com:8080/sap/a?b=1` )
      exp = `http://example.com:8080/sap/a` ).
    cl_abap_unit_assert=>assert_equals(
      act = abs_url( `https://Example.com/x/y/` )
      exp = `https://Example.com:443/x/y/` ).
    cl_abap_unit_assert=>assert_equals(
      act = abs_url( `HTTP://example.com:80/z` )
      exp = `http://example.com:80/z` ).
    cl_abap_unit_assert=>assert_equals(
      act = abs_url( `http://user:pw@example.com/z` )
      exp = `http://example.com:80/z` ).
    cl_abap_unit_assert=>assert_equals(
      act = abs_url( `http://[::1]:8000/z` )
      exp = `http://[::1]:8000/z` ).
    cl_abap_unit_assert=>assert_equals(
      act = abs_url( `http://example.com/a%20b?c=d e` )
      exp = `http://example.com:80/a%20b` ).

    cl_abap_unit_assert=>assert_equals(
      act = abs_url( `https://example.com` )
      exp = `https://example.com:443` ).
    cl_abap_unit_assert=>assert_equals(
      act = abs_url( `https://example.com/` )
      exp = `https://example.com:443/` ).

* PATH replaces the path, as it is
    cl_abap_unit_assert=>assert_equals(
      act = abs_url( url  = `http://example.com:8080/sap/a?b=1`
                     path = `/x/y?z=1` )
      exp = `http://example.com:8080/x/y?z=1` ).
    cl_abap_unit_assert=>assert_equals(
      act = abs_url( url  = `http://example.com:8080/sap/a`
                     path = `rel` )
      exp = `http://example.com:8080rel` ).
    cl_abap_unit_assert=>assert_equals(
      act = abs_url( url  = `https://example.com`
                     path = `/p q` )
      exp = `https://example.com:443/p q` ).
  ENDMETHOD.

  METHOD create_abs_url_request_uri.
    DATA li_client TYPE REF TO if_http_client.
    cl_http_client=>create_by_url(
      EXPORTING
        url    = `http://example.com:8080/sap/a?b=1`
      IMPORTING
        client = li_client ).
    cl_http_utility=>set_request_uri(
      request = li_client->request
      uri     = `/other/p?x=y` ).
    cl_abap_unit_assert=>assert_equals(
      act = li_client->create_abs_url( )
      exp = `http://example.com:8080/other/p` ).
  ENDMETHOD.

  METHOD authenticate_non_ascii.
* characters outside ASCII become "#", also those of ISO-8859-1
    DATA li_client TYPE REF TO if_http_client.
    cl_http_client=>create_by_url(
      EXPORTING
        url    = `http://example.com/x`
      IMPORTING
        client = li_client ).
    li_client->authenticate(
      username = |u{ cl_abap_conv_in_ce=>uccp( '00E4' ) }|
      password = |p{ cl_abap_conv_in_ce=>uccp( '20AC' ) }| ).
    cl_abap_unit_assert=>assert_equals(
      act = li_client->request->get_header_field( `authorization` )
      exp = `Basic dSM6cCM=` ).
  ENDMETHOD.

  METHOD parses_url_components.

    TYPES: BEGIN OF ty_url_case,
             url   TYPE string,
             host  TYPE string,
             uri   TYPE string,
             query TYPE string,
           END OF ty_url_case.

    DATA lv_host TYPE string.
    DATA lv_uri TYPE string.
    DATA lv_query TYPE string.
    DATA lt_cases TYPE STANDARD TABLE OF ty_url_case WITH EMPTY KEY.

    lt_cases = VALUE #(
      ( url   = 'https://host/path'
        host  = 'https://host'
        uri   = '/path'
        query = '' )
      ( url   = 'https://host:5000/v2/a/b/manifests/latest'
        host  = 'https://host:5000'
        uri   = '/v2/a/b/manifests/latest'
        query = '' )
      ( url   = 'https://host:5000/v2/a/b/blobs/sha256:abc'
        host  = 'https://host:5000'
        uri   = '/v2/a/b/blobs/sha256:abc'
        query = '' )
      ( url   = 'https://host/p?x=1&y=2'
        host  = 'https://host'
        uri   = '/p'
        query = 'x=1&y=2' )
      ( url   = 'https://host'
        host  = 'https://host'
        uri   = ''
        query = '' )
      ( url   = 'https://host?x=1'
        host  = 'https://host'
        uri   = ''
        query = 'x=1' )
      ( url   = 'https://host/'
        host  = 'https://host'
        uri   = '/'
        query = '' ) ).

    LOOP AT lt_cases INTO DATA(ls_case).
      cl_http_client=>parse_url(
        EXPORTING
          url   = ls_case-url
        IMPORTING
          host  = lv_host
          uri   = lv_uri
          query = lv_query ).
      cl_abap_unit_assert=>assert_equals(
        act = lv_host
        exp = ls_case-host ).
      cl_abap_unit_assert=>assert_equals(
        act = lv_uri
        exp = ls_case-uri ).
      cl_abap_unit_assert=>assert_equals(
        act = lv_query
        exp = ls_case-query ).
    ENDLOOP.

  ENDMETHOD.
ENDCLASS.

CLASS ltcl_timeout DEFINITION FOR TESTING RISK LEVEL CRITICAL DURATION MEDIUM FINAL.
  PRIVATE SECTION.
    DATA mi_client TYPE REF TO if_http_client.
    METHODS setup.
    METHODS teardown.
    METHODS stalled_response FOR TESTING.
    METHODS stalled_body FOR TESTING.
    METHODS stalled_tls FOR TESTING.
    METHODS invalid_timeout FOR TESTING.
    METHODS timeout_modes FOR TESTING.
    METHODS check_timeout IMPORTING iv_path TYPE string.
ENDCLASS.

CLASS ltcl_timeout IMPLEMENTATION.
  METHOD setup.
    DATA lv_url TYPE string.
    WRITE '@KERNEL const http = await import("node:http");'.
    WRITE '@KERNEL this.sockets = new Set(); this.timers = new Set(); this.requests = 0;'.
    WRITE '@KERNEL this.server = http.createServer((req, res) => {'.
    WRITE '@KERNEL   this.requests++;'.
    WRITE '@KERNEL   if (req.url === "/ok") { res.end("ok"); return; }'.
    WRITE '@KERNEL   if (req.url === "/body") { res.writeHead(200); res.write("partial"); }'.
    WRITE '@KERNEL   const timer = setTimeout(() => { this.timers.delete(timer); res.end("done"); }, 2200);'.
    WRITE '@KERNEL   this.timers.add(timer);'.
    WRITE '@KERNEL });'.
    WRITE '@KERNEL this.server.on("connection", socket => { this.sockets.add(socket); socket.on("close", () => this.sockets.delete(socket)); });'.
    WRITE '@KERNEL await new Promise(resolve => this.server.listen(0, "127.0.0.1", resolve));'.
    WRITE '@KERNEL lv_url.set("http://127.0.0.1:" + this.server.address().port);'.
    cl_http_client=>create_by_url( EXPORTING url = lv_url IMPORTING client = mi_client ).
  ENDMETHOD.

  METHOD teardown.
    DATA li_client TYPE REF TO if_http_client.
    li_client = mi_client.
    WRITE '@KERNEL for (const timer of this.timers) clearTimeout(timer);'.
    WRITE '@KERNEL for (const socket of this.sockets) socket.destroy();'.
    WRITE '@KERNEL if (li_client.get().agent) li_client.get().agent.destroy();'.
    WRITE '@KERNEL await new Promise(resolve => this.server.close(resolve));'.
    WRITE '@KERNEL if (this.rawServer) await new Promise(resolve => this.rawServer.close(resolve));'.
  ENDMETHOD.

  METHOD check_timeout.
    DATA lv_code TYPE i.
    DATA lv_message TYPE string.
    mi_client->request->set_header_field( name  = '~request_uri'
                                          value = iv_path ).
    mi_client->send( EXPORTING timeout = 1 EXCEPTIONS OTHERS = 9 ).
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    mi_client->receive( EXCEPTIONS http_communication_failure = 1 OTHERS = 9 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
    mi_client->get_last_error( IMPORTING code = lv_code message = lv_message ).
    cl_abap_unit_assert=>assert_equals( act = lv_code
                                        exp = 402 ).
    cl_abap_unit_assert=>assert_equals( act = lv_message
                                        exp = 'Connection to partner timed out after 1s.' ).
    cl_abap_unit_assert=>assert_initial( mi_client->response->get_data( ) ).
    mi_client->request->set_header_field( name  = '~request_uri'
                                          value = '/ok' ).
    mi_client->send( ).
    mi_client->receive( ).
    cl_abap_unit_assert=>assert_equals( act = mi_client->response->get_cdata( )
                                        exp = 'ok' ).
  ENDMETHOD.

  METHOD stalled_response.
    check_timeout( '/slow' ).
  ENDMETHOD.

  METHOD stalled_body.
    check_timeout( '/body' ).
  ENDMETHOD.

  METHOD stalled_tls.
    DATA lv_url TYPE string.
    DATA lv_code TYPE i.
    WRITE '@KERNEL const net = await import("node:net");'.
    WRITE '@KERNEL this.rawServer = net.createServer(socket => {'.
    WRITE '@KERNEL   this.sockets.add(socket); socket.on("close", () => this.sockets.delete(socket));'.
    WRITE '@KERNEL   const timer = setTimeout(() => socket.destroy(), 2200); this.timers.add(timer);'.
    WRITE '@KERNEL });'.
    WRITE '@KERNEL await new Promise(resolve => this.rawServer.listen(0, "127.0.0.1", resolve));'.
    WRITE '@KERNEL lv_url.set("https://127.0.0.1:" + this.rawServer.address().port);'.
    cl_http_client=>create_by_url( EXPORTING url = lv_url IMPORTING client = mi_client ).
    mi_client->send( EXPORTING timeout = 1 EXCEPTIONS OTHERS = 9 ).
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    mi_client->receive( EXCEPTIONS http_communication_failure = 1 OTHERS = 9 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
    mi_client->get_last_error( IMPORTING code = lv_code ).
    cl_abap_unit_assert=>assert_equals( act = lv_code
                                        exp = 402 ).
  ENDMETHOD.

  METHOD invalid_timeout.
    DATA lv_requests TYPE i.
    DATA lv_code TYPE i.
    mi_client->send( EXPORTING timeout = -5 EXCEPTIONS http_invalid_timeout = 4 OTHERS = 9 ).
    cl_abap_unit_assert=>assert_subrc( exp = 4 ).
    mi_client->receive( EXCEPTIONS http_communication_failure = 1 OTHERS = 9 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
    mi_client->get_last_error( IMPORTING code = lv_code ).
    cl_abap_unit_assert=>assert_equals( act = lv_code
                                        exp = 17 ).
    WRITE '@KERNEL lv_requests.set(this.requests);'.
    cl_abap_unit_assert=>assert_equals( act = lv_requests
                                        exp = 0 ).
  ENDMETHOD.

  METHOD timeout_modes.
    mi_client->request->set_header_field( name  = '~request_uri'
                                          value = '/ok' ).
    mi_client->send( timeout = 1 ).
    mi_client->receive( ).
    mi_client->request->set_header_field( name  = '~request_uri'
                                          value = '/slow' ).
    mi_client->send( timeout = 0 ).
    mi_client->receive( ).
    cl_abap_unit_assert=>assert_equals( act = mi_client->response->get_cdata( )
                                        exp = 'done' ).
    mi_client->send( timeout = -1 ).
    mi_client->receive( ).
    cl_abap_unit_assert=>assert_equals( act = mi_client->response->get_cdata( )
                                        exp = 'done' ).
    mi_client->send( timeout = 5 ).
    mi_client->receive( ).
    cl_abap_unit_assert=>assert_equals( act = mi_client->response->get_cdata( )
                                        exp = 'done' ).
  ENDMETHOD.
ENDCLASS.
