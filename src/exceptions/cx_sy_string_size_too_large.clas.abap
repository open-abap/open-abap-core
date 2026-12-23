CLASS cx_sy_string_size_too_large DEFINITION PUBLIC INHERITING FROM cx_dynamic_check.

  PUBLIC SECTION.
    METHODS if_message~get_text REDEFINITION.

ENDCLASS.

CLASS cx_sy_string_size_too_large IMPLEMENTATION.

  METHOD if_message~get_text.
    result = 'The string would exceed its maximum size'.
  ENDMETHOD.

ENDCLASS.
