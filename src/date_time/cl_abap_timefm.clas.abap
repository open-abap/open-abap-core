CLASS cl_abap_timefm DEFINITION PUBLIC.
  PUBLIC SECTION.
    TYPES ty_format TYPE i.
    TYPES ty_timefm TYPE c LENGTH 1.

    CONSTANTS iso TYPE ty_format VALUE 1.
    CONSTANTS environment TYPE ty_format VALUE 3.

    CLASS-METHODS conv_time_ext_to_int
      IMPORTING
        time_ext      TYPE csequence
        is_24_allowed TYPE abap_bool DEFAULT abap_false
      EXPORTING
        time_int      TYPE t
      RAISING
        cx_abap_timefm_invalid.

    CLASS-METHODS conv_time_int_to_ext
      IMPORTING
        time_int            TYPE t
        without_seconds     TYPE abap_bool DEFAULT abap_false
        format_according_to TYPE ty_format DEFAULT environment
      EXPORTING
        time_ext            TYPE string
      RAISING
        cx_parameter_invalid_range.

    CLASS-METHODS get_environment_timefm
      RETURNING
        VALUE(timefm) TYPE ty_timefm.
ENDCLASS.

CLASS cl_abap_timefm IMPLEMENTATION.

  METHOD conv_time_ext_to_int.
    DATA lv_text TYPE string.

    IF is_24_allowed = abap_true AND time_ext = '24:00:00'.
      time_int = '240000'.
      RETURN.
    ENDIF.

    FIND REGEX '^([0-1]?[0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$' IN time_ext.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE cx_abap_timefm_invalid.
    ENDIF.

    lv_text = time_ext.
    REPLACE ALL OCCURRENCES OF ':' IN lv_text WITH ''.
    IF strlen( lv_text ) = 5.
      lv_text = '0' && lv_text.
    ENDIF.
    time_int = lv_text.
  ENDMETHOD.

  METHOD conv_time_int_to_ext.
    time_ext = |{ time_int TIME = ISO }|.
    IF without_seconds = abap_true.
      time_ext = time_ext(5).
    ENDIF.
  ENDMETHOD.

  METHOD get_environment_timefm.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

ENDCLASS.