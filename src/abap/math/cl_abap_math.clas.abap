CLASS cl_abap_math DEFINITION PUBLIC.
  PUBLIC SECTION.
    CONSTANTS min_int4 TYPE i VALUE -2147483648.
    CONSTANTS max_int4 TYPE i VALUE 2147483647.

    CONSTANTS max_int8 TYPE int8 VALUE 9223372036854775807.
    CONSTANTS min_int8 TYPE int8 VALUE -9223372036854775808.

    CONSTANTS round_ceiling   TYPE i VALUE 0.
    CONSTANTS round_up        TYPE i VALUE 1.
    CONSTANTS round_half_up   TYPE i VALUE 2.
    CONSTANTS round_half_even TYPE i VALUE 3.
    CONSTANTS round_half_down TYPE i VALUE 4.
    CONSTANTS round_down      TYPE i VALUE 5.
    CONSTANTS round_floor     TYPE i VALUE 6.
    CONSTANTS scientific      TYPE i VALUE 7.

    "! the number of decimal places of the value without its trailing zeros,
    "! negative for trailing zeros in front of the decimal point
    CLASS-METHODS get_scale_normalized
      IMPORTING
        VALUE(val)   TYPE decfloat34
      RETURNING
        VALUE(scale) TYPE i.
ENDCLASS.

CLASS cl_abap_math IMPLEMENTATION.

  METHOD get_scale_normalized.
    IF val = 0.
      RETURN.
    ENDIF.

    val = abs( val ).
    WHILE frac( val ) <> 0.
      val = val * 10.
      scale = scale + 1.
    ENDWHILE.

    IF scale = 0.
      WHILE frac( val / 10 ) = 0.
        val = val / 10.
        scale = scale - 1.
      ENDWHILE.
    ENDIF.
  ENDMETHOD.

ENDCLASS.