CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS line_not_found FOR TESTING RAISING cx_root.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD line_not_found.

    DATA lt_table TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA lv_row   TYPE i.

    TRY.
        lv_row = lt_table[ 1 ].
        cl_abap_unit_assert=>fail( ).
      CATCH cx_sy_itab_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
