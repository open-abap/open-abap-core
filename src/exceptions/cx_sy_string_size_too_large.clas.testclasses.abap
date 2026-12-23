CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS caught_by_superclass FOR TESTING RAISING cx_root.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD caught_by_superclass.

    DATA lx_error TYPE REF TO cx_dynamic_check.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_string_size_too_large.
      CATCH cx_dynamic_check INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'The string would exceed its maximum size' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

ENDCLASS.
