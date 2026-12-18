CLASS cl_abap_datfm DEFINITION PUBLIC.
  PUBLIC SECTION.
    TYPES ty_datfm TYPE c LENGTH 1.

    CLASS-METHODS get_datfm
      RETURNING
        VALUE(ex_datfm) TYPE ty_datfm.

    CLASS-METHODS get_delimiter
      IMPORTING
        im_datfm     TYPE ty_datfm
      EXPORTING
        ex_delimiter TYPE c
      RAISING
        cx_abap_datfm_format_unknown.

    CLASS-METHODS get_country_datfm
      IMPORTING
        country         TYPE land1
      RETURNING
        VALUE(ex_datfm) TYPE ty_datfm.

    CLASS-METHODS conv_date_ext_to_int
      IMPORTING
        im_datext    TYPE csequence
        im_datfmdes  TYPE char1 OPTIONAL
      EXPORTING
        ex_datint    TYPE d
        ex_datfmused TYPE char1
      RAISING
        cx_abap_datfm.

    CLASS-METHODS get_date_format_des
      IMPORTING
        im_datfm      TYPE char1 OPTIONAL
        im_langu      TYPE spras DEFAULT sy-langu
        im_plain      TYPE abap_bool DEFAULT abap_false
        im_long       TYPE abap_bool DEFAULT abap_false
      EXPORTING
        ex_dateformat TYPE csequence
      RAISING
        cx_abap_datfm.

    CLASS-METHODS conv_period_ext_to_int
      IMPORTING
        im_periodext TYPE csequence
      EXPORTING
        ex_periodint TYPE csequence
      RAISING
        cx_abap_datfm.

    CLASS-METHODS conv_date_int_to_ext
      IMPORTING
        im_datint    TYPE d
        im_datfmdes  TYPE ty_datfm OPTIONAL
      EXPORTING
        ex_datext    TYPE csequence
        ex_datfmused TYPE ty_datfm
      RAISING
        cx_abap_datfm_format_unknown.

  PRIVATE SECTION.
    CONSTANTS ddmmyyyy_dot_seperated TYPE c VALUE '1'.
    CONSTANTS yyyymmdd_dot_seperated TYPE c VALUE '4'.
ENDCLASS.

CLASS cl_abap_datfm IMPLEMENTATION.
  METHOD get_datfm.
* todo, the format of the user, there are no user defaults
    ex_datfm = ddmmyyyy_dot_seperated.
  ENDMETHOD.

  METHOD get_delimiter.
    CASE im_datfm.
      WHEN '1' OR '4' OR '7'.
        ex_delimiter = '.'.
      WHEN '2' OR '5' OR '8' OR 'A' OR 'B' OR 'C'.
        ex_delimiter = '/'.
      WHEN '3' OR '6' OR '9'.
        ex_delimiter = '-'.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE cx_abap_datfm_format_unknown.
    ENDCASE.
  ENDMETHOD.

  METHOD get_country_datfm.
* todo, read the format of the country from T005X
    ex_datfm = get_datfm( ).
  ENDMETHOD.

  METHOD conv_date_int_to_ext.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD conv_period_ext_to_int.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD conv_date_ext_to_int.
    DATA regex_ddmmyyyy_dot_seperated TYPE string VALUE '^(0[0-9]|[12][0-9]|3[01])[- \..](0[0-9]|1[012])[- \..]\d\d\d\d$'.
    DATA regex_yyyymmdd_dot_seperated TYPE string VALUE '^\d\d\d\d[- \..](0[0-9]|1[012])[- \..](0[0-9]|[12][0-9]|3[01])$'.
    DATA regex_yyyymmdd_no_dot TYPE string VALUE '^(\d{4})(0[0-9]|1[012])(0[0-9]|[12][0-9]|3[01])$'.

    DATA datfm TYPE ty_datfm.

    IF im_datfmdes IS SUPPLIED.
      datfm = im_datfmdes.
    ELSE.
      datfm = get_datfm( ).
    ENDIF.

    IF datfm <> ddmmyyyy_dot_seperated
        AND datfm <> yyyymmdd_dot_seperated.
      RAISE EXCEPTION TYPE cx_abap_datfm.
    ENDIF.

    FIND ALL OCCURRENCES OF REGEX regex_ddmmyyyy_dot_seperated IN im_datext.
    IF sy-subrc = 0.
      ex_datint = im_datext+6(4) && im_datext+3(2) && im_datext(2).
      ex_datfmused = ddmmyyyy_dot_seperated.
      RETURN.
    ENDIF.

    FIND ALL OCCURRENCES OF REGEX regex_yyyymmdd_dot_seperated IN im_datext.
    IF sy-subrc = 0.
      ex_datint = im_datext(4) && im_datext+5(2) && im_datext+8(2).
      ex_datfmused = yyyymmdd_dot_seperated.
      RETURN.
    ENDIF.

    FIND ALL OCCURRENCES OF REGEX regex_yyyymmdd_no_dot IN im_datext.
    IF sy-subrc = 0.
      ex_datint = im_datext.
      ex_datfmused = yyyymmdd_dot_seperated.
      RETURN.
    ENDIF.

    RAISE EXCEPTION TYPE cx_abap_datfm.
  ENDMETHOD.

  METHOD get_date_format_des.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

ENDCLASS.