CLASS cx_sy_conversion_inexact_fltp DEFINITION PUBLIC INHERITING FROM cx_sy_conversion_error.

  PUBLIC SECTION.
    METHODS if_message~get_text REDEFINITION.

ENDCLASS.

CLASS cx_sy_conversion_inexact_fltp IMPLEMENTATION.

  METHOD if_message~get_text.
    result = 'The number has no exact floating point representation'.
  ENDMETHOD.

ENDCLASS.
