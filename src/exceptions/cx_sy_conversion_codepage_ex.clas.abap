CLASS cx_sy_conversion_codepage_ex DEFINITION PUBLIC INHERITING FROM cx_sy_conversion_error.

  PUBLIC SECTION.
    METHODS if_message~get_text REDEFINITION.

ENDCLASS.

CLASS cx_sy_conversion_codepage_ex IMPLEMENTATION.

  METHOD if_message~get_text.
    result = 'The text contains characters that cannot be converted to the code page'.
  ENDMETHOD.

ENDCLASS.
