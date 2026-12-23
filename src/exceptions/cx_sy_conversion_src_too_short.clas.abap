CLASS cx_sy_conversion_src_too_short DEFINITION PUBLIC INHERITING FROM cx_sy_conversion_error.

  PUBLIC SECTION.
    METHODS if_message~get_text REDEFINITION.

ENDCLASS.

CLASS cx_sy_conversion_src_too_short IMPLEMENTATION.

  METHOD if_message~get_text.
    result = 'The source value is too short for the target type'.
  ENDMETHOD.

ENDCLASS.
