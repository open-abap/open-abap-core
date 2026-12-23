CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS tab_range_out_of_bounds FOR TESTING RAISING cx_root.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD tab_range_out_of_bounds.

    DATA lx_error TYPE REF TO cx_sy_data_access_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_tab_range_out_of_bounds.
      CATCH cx_sy_data_access_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'The specified range of the internal table is not valid' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

ENDCLASS.
