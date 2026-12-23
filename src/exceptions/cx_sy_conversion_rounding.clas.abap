CLASS cx_sy_conversion_rounding DEFINITION PUBLIC INHERITING FROM cx_sy_conversion_error.

  PUBLIC SECTION.
    METHODS if_message~get_text REDEFINITION.

ENDCLASS.

CLASS cx_sy_conversion_rounding IMPLEMENTATION.

  METHOD if_message~get_text.
    result = 'The exact result would have to be rounded'.
  ENDMETHOD.

ENDCLASS.
