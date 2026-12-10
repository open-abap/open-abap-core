CLASS cx_sy_rtti_syntax_error DEFINITION PUBLIC INHERITING FROM cx_sy_rtti_no_check.
  PUBLIC SECTION.
    DATA error_message TYPE string.
    DATA error_program TYPE syrepid.
    DATA error_include TYPE syrepid.
    DATA error_line TYPE int4.

    METHODS constructor
      IMPORTING
        textid        LIKE textid OPTIONAL
        previous      LIKE previous OPTIONAL
        error_message TYPE string OPTIONAL
        error_program TYPE syrepid OPTIONAL
        error_include TYPE syrepid OPTIONAL
        error_line    TYPE int4 OPTIONAL.
ENDCLASS.

CLASS cx_sy_rtti_syntax_error IMPLEMENTATION.
  METHOD constructor.
    super->constructor(
      textid   = textid
      previous = previous ).
    me->error_message = error_message.
    me->error_program = error_program.
    me->error_include = error_include.
    me->error_line = error_line.
  ENDMETHOD.
ENDCLASS.
