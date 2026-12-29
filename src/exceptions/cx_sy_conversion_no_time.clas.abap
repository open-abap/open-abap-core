CLASS cx_sy_conversion_no_time DEFINITION PUBLIC INHERITING FROM cx_sy_conversion_error.

  PUBLIC SECTION.
    METHODS if_message~get_text REDEFINITION.

ENDCLASS.

CLASS cx_sy_conversion_no_time IMPLEMENTATION.

  METHOD if_message~get_text.
    result = 'The value is not a valid time'.
  ENDMETHOD.

ENDCLASS.
