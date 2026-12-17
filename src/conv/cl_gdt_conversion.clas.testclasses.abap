CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PUBLIC SECTION.
    METHODS date_time_inbound FOR TESTING RAISING cx_static_check.
    METHODS amount_outbound_dkk FOR TESTING RAISING cx_static_check.
    METHODS amount_outbound_vnd FOR TESTING RAISING cx_static_check.
    METHODS language_code_outbound1 FOR TESTING RAISING cx_static_check.
    METHODS language_code_outbound2 FOR TESTING RAISING cx_static_check.
    METHODS indicator_outbound FOR TESTING RAISING cx_static_check.
    METHODS date_time_outbound_short FOR TESTING RAISING cx_static_check.
    METHODS date_time_outbound_long FOR TESTING RAISING cx_static_check.
    METHODS date_time_outbound_date_time FOR TESTING RAISING cx_static_check.
    METHODS date_time_outbound_local FOR TESTING RAISING cx_static_check.
    METHODS date_time_outbound_initial FOR TESTING RAISING cx_static_check.
    METHODS date_time_outbound_error FOR TESTING RAISING cx_static_check.
    METHODS date_time_round_trip FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD amount_outbound_dkk.
    DATA lv_value TYPE p LENGTH 11 DECIMALS 2.
    lv_value = 100.
    cl_gdt_conversion=>amount_outbound(
      EXPORTING
        im_value         = lv_value
        im_currency_code = 'DKK'
      IMPORTING
        ex_value         = lv_value ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_value
      exp = 100 ).
  ENDMETHOD.

  METHOD amount_outbound_vnd.
    DATA lv_value TYPE p LENGTH 11 DECIMALS 2.
    lv_value = 100.
    cl_gdt_conversion=>amount_outbound(
      EXPORTING
        im_value         = lv_value
        im_currency_code = 'VND'
      IMPORTING
        ex_value         = lv_value ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_value
      exp = 10000 ).
  ENDMETHOD.

  METHOD date_time_inbound.

    DATA lv_string    TYPE string.
    DATA lv_date      TYPE d.
    DATA lv_timestamp TYPE timestamp.

    lv_string = |2021-02-24T07:08:20Z|.

    cl_gdt_conversion=>date_time_inbound(
      EXPORTING
        im_value       = lv_string
      IMPORTING
        ex_value_short = lv_timestamp ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_timestamp
      exp = 20210224070820 ).

    CONVERT TIME STAMP lv_timestamp TIME ZONE 'UTC' INTO DATE lv_date.

    cl_abap_unit_assert=>assert_equals(
      act = lv_date
      exp = '20210224' ).

  ENDMETHOD.

  METHOD language_code_outbound1.

    DATA lv_laiso TYPE laiso.

    cl_gdt_conversion=>language_code_outbound(
      EXPORTING
        im_value = 'E'
      IMPORTING
        ex_value = lv_laiso ).

    cl_abap_unit_assert=>assert_equals(
      exp = 'en'
      act = lv_laiso ).

  ENDMETHOD.

  METHOD language_code_outbound2.

    DATA lv_laiso TYPE laiso.

    TRY.
        cl_gdt_conversion=>language_code_outbound(
          EXPORTING
            im_value = space
          IMPORTING
            ex_value = lv_laiso ).
        cl_abap_unit_assert=>fail( ).
      CATCH cx_gdt_conversion.
    ENDTRY.

  ENDMETHOD.

  METHOD indicator_outbound.
    DATA lv_value TYPE xsdboolean.

    cl_gdt_conversion=>indicator_outbound(
      EXPORTING
        im_value = abap_true
      IMPORTING
        ex_value = lv_value ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_value
      exp = abap_true ).

    cl_gdt_conversion=>indicator_outbound(
      EXPORTING
        im_value = abap_false
      IMPORTING
        ex_value = lv_value ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_value
      exp = abap_false ).
  ENDMETHOD.

  METHOD date_time_outbound_short.
    DATA lv_timestamp TYPE timestamp.
    DATA lv_string    TYPE string.

    lv_timestamp = 20240517083000.

    cl_gdt_conversion=>date_time_outbound(
      EXPORTING
        im_value_short = lv_timestamp
      IMPORTING
        ex_value       = lv_string ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = '2024-05-17T08:30:00Z' ).
  ENDMETHOD.

  METHOD date_time_outbound_long.
    DATA lv_timestamp TYPE timestampl.
    DATA lv_string    TYPE string.

    lv_timestamp = '20240517083000.1234567'.
    cl_gdt_conversion=>date_time_outbound(
      EXPORTING
        im_value_long = lv_timestamp
      IMPORTING
        ex_value      = lv_string ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = '2024-05-17T08:30:00.1234567Z' ).

    lv_timestamp = '20240517083000.5'.
    cl_gdt_conversion=>date_time_outbound(
      EXPORTING
        im_value_long = lv_timestamp
      IMPORTING
        ex_value      = lv_string ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = '2024-05-17T08:30:00.5Z' ).

    lv_timestamp = 20240517083000.
    cl_gdt_conversion=>date_time_outbound(
      EXPORTING
        im_value_long = lv_timestamp
      IMPORTING
        ex_value      = lv_string ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = '2024-05-17T08:30:00Z' ).
  ENDMETHOD.

  METHOD date_time_outbound_date_time.
    DATA lv_string TYPE c LENGTH 30.

    cl_gdt_conversion=>date_time_outbound(
      EXPORTING
        im_date  = '20240517'
        im_time  = '083000'
      IMPORTING
        ex_value = lv_string ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = '2024-05-17T08:30:00Z' ).

    cl_gdt_conversion=>date_time_outbound(
      EXPORTING
        im_date     = '20240517'
        im_time     = '103000'
        im_timezone = 'CET'
      IMPORTING
        ex_value    = lv_string ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = '2024-05-17T08:30:00Z' ).
  ENDMETHOD.

  METHOD date_time_outbound_local.
    DATA lv_timestamp TYPE timestamp.
    DATA lv_string    TYPE string.

    lv_timestamp = 20240517083000.
    cl_gdt_conversion=>date_time_outbound(
      EXPORTING
        im_value_short = lv_timestamp
        im_local_time  = abap_true
        im_timezone    = 'CET'
      IMPORTING
        ex_value       = lv_string ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = '2024-05-17T10:30:00+02:00' ).

    lv_timestamp = 20240117083000.
    cl_gdt_conversion=>date_time_outbound(
      EXPORTING
        im_value_short = lv_timestamp
        im_local_time  = abap_true
        im_timezone    = 'EST'
      IMPORTING
        ex_value       = lv_string ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = '2024-01-17T03:30:00-05:00' ).
  ENDMETHOD.

  METHOD date_time_outbound_initial.
    DATA lv_string TYPE string.

    lv_string = 'hello'.
    cl_gdt_conversion=>date_time_outbound( IMPORTING ex_value = lv_string ).
    cl_abap_unit_assert=>assert_initial( lv_string ).
  ENDMETHOD.

  METHOD date_time_outbound_error.
    DATA lv_string TYPE string.
    DATA lx_error  TYPE REF TO cx_gdt_conversion.

    TRY.
        cl_gdt_conversion=>date_time_outbound(
          EXPORTING
            im_time  = '083000'
          IMPORTING
            ex_value = lv_string ).
        cl_abap_unit_assert=>fail( ).
      CATCH cx_gdt_conversion INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->gdt_name
          exp = 'DateTime' ).
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->gdt_value
          exp = '083000' ).
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->message-id
          exp = '00' ).
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->message-number
          exp = '001' ).
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->message-message
          exp = 'Invalid DateTime value "083000"' ).
    ENDTRY.
  ENDMETHOD.

  METHOD date_time_round_trip.
    DATA lv_timestamp TYPE timestamp.
    DATA lv_result    TYPE timestamp.
    DATA lv_string    TYPE string.

    lv_timestamp = 20210224070820.

    cl_gdt_conversion=>date_time_outbound(
      EXPORTING
        im_value_short = lv_timestamp
      IMPORTING
        ex_value       = lv_string ).

    cl_gdt_conversion=>date_time_inbound(
      EXPORTING
        im_value       = lv_string
      IMPORTING
        ex_value_short = lv_result ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_result
      exp = lv_timestamp ).

    lv_string = |2021-02-24T07:08:20Z|.

    cl_gdt_conversion=>date_time_inbound(
      EXPORTING
        im_value       = lv_string
      IMPORTING
        ex_value_short = lv_timestamp ).

    cl_gdt_conversion=>date_time_outbound(
      EXPORTING
        im_value_short = lv_timestamp
      IMPORTING
        ex_value       = lv_string ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_string
      exp = |2021-02-24T07:08:20Z| ).
  ENDMETHOD.

ENDCLASS.
