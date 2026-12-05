CLASS cl_abap_intfdescr DEFINITION PUBLIC INHERITING FROM cl_abap_objectdescr.
  PUBLIC SECTION.

    DATA intf_kind TYPE string.

    METHODS applies_to
      IMPORTING
        p_object      TYPE REF TO object
      RETURNING
        VALUE(p_bool) TYPE abap_bool.

ENDCLASS.

CLASS cl_abap_intfdescr IMPLEMENTATION.

  METHOD applies_to.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

ENDCLASS.
