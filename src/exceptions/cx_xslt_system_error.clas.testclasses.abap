CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS runtime_error FOR TESTING RAISING cx_root.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD runtime_error.

    TRY.
        RAISE EXCEPTION TYPE cx_xslt_runtime_error.
      CATCH cx_xslt_system_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
