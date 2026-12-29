CLASS cx_sy_strg_format DEFINITION PUBLIC INHERITING FROM cx_dynamic_check.

  PUBLIC SECTION.
    METHODS if_message~get_text REDEFINITION.

ENDCLASS.

CLASS cx_sy_strg_format IMPLEMENTATION.

  METHOD if_message~get_text.
    result = 'The value of a formatting option in a string template is not valid'.
  ENDMETHOD.

ENDCLASS.
