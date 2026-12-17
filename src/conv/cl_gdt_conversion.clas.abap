CLASS cl_gdt_conversion DEFINITION PUBLIC.

  PUBLIC SECTION.
    CLASS-METHODS language_code_outbound
      IMPORTING
        im_value TYPE spras
      EXPORTING
        ex_value TYPE laiso.

    CLASS-METHODS language_code_inbound
      IMPORTING
        im_value TYPE csequence
      EXPORTING
        ex_value TYPE spras
      RAISING
        cx_gdt_conversion.

    CLASS-METHODS amount_outbound
      IMPORTING
        im_value         TYPE p
        im_currency_code TYPE clike
      EXPORTING
        ex_value         TYPE p
        ex_currency_code TYPE isocd
      RAISING
        cx_gdt_conversion.

    CLASS-METHODS country_code_outbound
      IMPORTING
        im_value TYPE land1
      EXPORTING
        ex_value TYPE csequence
      RAISING
        cx_gdt_conversion.

    CLASS-METHODS date_time_inbound
      IMPORTING
        im_value       TYPE csequence
      EXPORTING
        ex_value_short TYPE timestamp
      RAISING
        cx_gdt_conversion.

    "! Formats a time stamp, or a date and time, as an ISO 8601 date time,
    "! eg. 2024-05-17T08:30:00Z. IM_DATE and IM_TIME are local time in IM_TIMEZONE,
    "! IM_LOCAL_TIME = abap_true outputs local time in IM_TIMEZONE with its UTC offset,
    "! IM_TIMEZONE defaults to UTC
    CLASS-METHODS date_time_outbound
      IMPORTING
        im_value_short TYPE timestamp OPTIONAL
        im_value_long  TYPE timestampl OPTIONAL
        im_date        TYPE sy-datum OPTIONAL
        im_time        TYPE sy-uzeit OPTIONAL
        im_local_time  TYPE flag OPTIONAL
        im_timezone    TYPE timezone OPTIONAL
      EXPORTING
        ex_value       TYPE csequence
      RAISING
        cx_gdt_conversion.

    CLASS-METHODS unit_code_inbound
      IMPORTING
        im_value TYPE csequence
      EXPORTING
        ex_value TYPE msehi
      RAISING
        cx_gdt_conversion.

    CLASS-METHODS indicator_outbound
      IMPORTING
        im_value TYPE any
      EXPORTING
        ex_value TYPE xsdboolean.

    CLASS-METHODS unit_code_outbound
      IMPORTING
        im_value TYPE msehi
      EXPORTING
        ex_value TYPE csequence
      RAISING
        cx_gdt_conversion.

  PRIVATE SECTION.
    CLASS-METHODS raise_error
      IMPORTING
        iv_gdt_name  TYPE string
        iv_gdt_value TYPE csequence
      RAISING
        cx_gdt_conversion.

ENDCLASS.

CLASS cl_gdt_conversion IMPLEMENTATION.

  METHOD indicator_outbound.
    ex_value = boolc( im_value IS NOT INITIAL ).
  ENDMETHOD.

  METHOD amount_outbound.
    DATA lv_value TYPE decfloat34.

    CASE im_currency_code.
      WHEN 'DKK' OR 'EUR' OR 'USD'.
        ex_value = im_value.
      WHEN 'VND'.
        lv_value = im_value * 100.
        ex_value = lv_value.
      WHEN OTHERS.
        ASSERT 1 = 'todo'.
    ENDCASE.
  ENDMETHOD.

  METHOD language_code_inbound.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD unit_code_outbound.
    CASE im_value.
      WHEN ''.
        raise_error( iv_gdt_name  = 'UnitCode'
                     iv_gdt_value = im_value ).
      WHEN 'ST'.
        ex_value = 'PCE'.
      WHEN 'KG'.
        ex_value = 'KGM'.
      WHEN 'CDM'.
        ex_value = 'DMQ'.
      WHEN OTHERS.
        ASSERT 1 = 'todo'.
    ENDCASE.
  ENDMETHOD.

  METHOD country_code_outbound.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD date_time_inbound.
    DATA lv_str TYPE string.

    IF im_value NP '*Z'.
      ASSERT 1 = 'todo, only handles UTC for now'.
    ENDIF.

    lv_str = im_value.
    REPLACE ALL OCCURRENCES OF '-' IN lv_str WITH ''.
    REPLACE ALL OCCURRENCES OF ':' IN lv_str WITH ''.
    REPLACE ALL OCCURRENCES OF 'T' IN lv_str WITH ''.
    REPLACE ALL OCCURRENCES OF 'Z' IN lv_str WITH ''.
    ex_value_short = lv_str.
  ENDMETHOD.

  METHOD date_time_outbound.
    DATA lv_stamp    TYPE timestamp.
    DATA lv_local    TYPE timestamp.
    DATA lv_zone     TYPE timezone.
    DATA lv_digits   TYPE n LENGTH 14.
    DATA lv_fraction TYPE n LENGTH 7.
    DATA lv_date     TYPE d.
    DATA lv_time     TYPE t.
    DATA lv_offset   TYPE i.
    DATA lv_hours    TYPE n LENGTH 2.
    DATA lv_minutes  TYPE n LENGTH 2.
    DATA lv_str      TYPE string.

    CLEAR ex_value.

    lv_zone = im_timezone.
    IF lv_zone IS INITIAL.
      lv_zone = 'UTC'.
    ENDIF.

    IF im_value_short IS NOT INITIAL.
      lv_stamp = im_value_short.
    ELSEIF im_value_long IS NOT INITIAL.
      lv_stamp = trunc( im_value_long ).
      lv_fraction = frac( im_value_long ) * 10000000.
    ELSEIF im_date IS NOT INITIAL.
      CONVERT DATE im_date TIME im_time INTO TIME STAMP lv_stamp TIME ZONE lv_zone.
      IF sy-subrc > 4.
        raise_error( iv_gdt_name  = 'DateTime'
                     iv_gdt_value = |{ im_date }{ im_time }| ).
      ENDIF.
    ELSEIF im_time IS NOT INITIAL.
      raise_error( iv_gdt_name  = 'DateTime'
                   iv_gdt_value = |{ im_time }| ).
    ELSE.
      RETURN.
    ENDIF.

    lv_digits = lv_stamp.
    IF im_local_time = abap_true.
      CONVERT TIME STAMP lv_stamp TIME ZONE lv_zone INTO DATE lv_date TIME lv_time.
      CONCATENATE lv_date lv_time INTO lv_digits.
      lv_local = lv_digits.
      lv_offset = cl_abap_tstmp=>subtract( tstmp1 = lv_local
                                           tstmp2 = lv_stamp ) / 60.
    ENDIF.

    lv_str = |{ lv_digits(4) }-{ lv_digits+4(2) }-{ lv_digits+6(2) }T{ lv_digits+8(2) }:{ lv_digits+10(2) }:{ lv_digits+12(2) }|.

    IF lv_fraction IS NOT INITIAL.
      lv_str = |{ lv_str }.{ lv_fraction }|.
      REPLACE REGEX '0+$' IN lv_str WITH ''.
    ENDIF.

    IF im_local_time = abap_true.
      lv_hours = abs( lv_offset ) DIV 60.
      lv_minutes = abs( lv_offset ) MOD 60.
      IF lv_offset < 0.
        lv_str = |{ lv_str }-{ lv_hours }:{ lv_minutes }|.
      ELSE.
        lv_str = |{ lv_str }+{ lv_hours }:{ lv_minutes }|.
      ENDIF.
    ELSE.
      lv_str = |{ lv_str }Z|.
    ENDIF.

    ex_value = lv_str.
  ENDMETHOD.

  METHOD raise_error.
    DATA ls_message TYPE bapiret2.
    DATA lv_value   TYPE string.

    lv_value = iv_gdt_value.
    ls_message-type = 'E'.
    ls_message-id = '00'.
    ls_message-number = '001'.
    ls_message-message_v1 = |Invalid { iv_gdt_name } value "|.
    ls_message-message_v2 = |{ lv_value }"|.
    ls_message-message = |Invalid { iv_gdt_name } value "{ lv_value }"|.

    RAISE EXCEPTION TYPE cx_gdt_conversion
      EXPORTING
        gdt_name  = iv_gdt_name
        gdt_value = lv_value
        message   = ls_message.
  ENDMETHOD.

  METHOD unit_code_inbound.

* todo, first look up in database, if there is no database connected, fallback to below

    CASE im_value.
      WHEN 'MTR'.
        ex_value = 'M'.
      WHEN 'PCE'.
        ex_value = 'PC'.
      WHEN 'KGM'.
        ex_value = 'KG'.
      WHEN 'LTR'.
        ex_value = 'L'.
      WHEN OTHERS.
        ASSERT 1 = 'todo'.
    ENDCASE.

  ENDMETHOD.

  METHOD language_code_outbound.

    cl_i18n_languages=>sap1_to_sap2(
      EXPORTING
        im_lang_sap1  = im_value
      RECEIVING
        re_lang_sap2  = ex_value
      EXCEPTIONS
        no_assignment = 1
        OTHERS        = 2 ).
    TRANSLATE ex_value TO LOWER CASE.
    IF sy-subrc <> 0.
      raise_error( iv_gdt_name  = 'LanguageCode'
                   iv_gdt_value = |{ im_value }| ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
