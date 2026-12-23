CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS operation_failure FOR TESTING RAISING cx_root.
    METHODS unsupported_function FOR TESTING RAISING cx_root.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD operation_failure.

    DATA lx_error TYPE REF TO cx_sy_arithmetic_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_operation_failure.
      CATCH cx_sy_arithmetic_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'The arithmetic operation failed' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

  METHOD unsupported_function.

    DATA lx_error TYPE REF TO cx_sy_arithmetic_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_unsupported_function.
      CATCH cx_sy_arithmetic_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'The function is not available for this calculation type' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

ENDCLASS.
