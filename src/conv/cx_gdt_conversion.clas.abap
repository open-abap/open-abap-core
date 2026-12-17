CLASS cx_gdt_conversion DEFINITION PUBLIC INHERITING FROM cx_dynamic_check.
  PUBLIC SECTION.
    CONSTANTS cx_gdt_conversion TYPE sotr_conc VALUE '40A1CE79878B3F49B1B01167BAFA09A2'.

    DATA gdt_name  TYPE string.
    DATA gdt_value TYPE string.
    DATA message   TYPE bapiret2.

    METHODS constructor
      IMPORTING
        textid    LIKE textid OPTIONAL
        previous  LIKE previous OPTIONAL
        gdt_name  TYPE string OPTIONAL
        gdt_value TYPE string OPTIONAL
        message   TYPE bapiret2 OPTIONAL.
ENDCLASS.

CLASS cx_gdt_conversion IMPLEMENTATION.
  METHOD constructor.
    super->constructor(
      textid   = textid
      previous = previous ).

    me->gdt_name = gdt_name.
    me->gdt_value = gdt_value.
    me->message = message.
  ENDMETHOD.
ENDCLASS.
