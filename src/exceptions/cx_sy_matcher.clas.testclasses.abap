CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS regex_too_complex FOR TESTING RAISING cx_root.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD regex_too_complex.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_regex_too_complex.
      CATCH cx_sy_matcher.
        RETURN.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
