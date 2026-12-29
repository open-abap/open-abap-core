CLASS cx_sy_operation_failure DEFINITION PUBLIC INHERITING FROM cx_sy_arithmetic_error.

  PUBLIC SECTION.
    METHODS if_message~get_text REDEFINITION.

ENDCLASS.

CLASS cx_sy_operation_failure IMPLEMENTATION.

  METHOD if_message~get_text.
    result = 'The arithmetic operation failed'.
  ENDMETHOD.

ENDCLASS.
