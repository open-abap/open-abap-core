CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS conversion_codepage FOR TESTING RAISING cx_root.
    METHODS conversion_codepage_ex FOR TESTING RAISING cx_root.
    METHODS conversion_exact_not_sup FOR TESTING RAISING cx_root.
    METHODS conversion_inexact_fltp FOR TESTING RAISING cx_root.
    METHODS conversion_no_date FOR TESTING RAISING cx_root.
    METHODS conversion_no_raw FOR TESTING RAISING cx_root.
    METHODS conversion_no_time FOR TESTING RAISING cx_root.
    METHODS conversion_not_supported FOR TESTING RAISING cx_root.
    METHODS conversion_rounding FOR TESTING RAISING cx_root.
    METHODS conversion_src_too_short FOR TESTING RAISING cx_root.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD conversion_codepage.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_conversion_codepage.
      CATCH cx_sy_conversion_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD conversion_codepage_ex.

    DATA lx_error TYPE REF TO cx_sy_conversion_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_conversion_codepage_ex.
      CATCH cx_sy_conversion_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'The text contains characters that cannot be converted to the code page' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

  METHOD conversion_exact_not_sup.

    DATA lx_error TYPE REF TO cx_sy_conversion_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_conversion_exact_not_sup.
      CATCH cx_sy_conversion_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'No lossless assignment is possible between these types' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

  METHOD conversion_inexact_fltp.

    DATA lx_error TYPE REF TO cx_sy_conversion_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_conversion_inexact_fltp.
      CATCH cx_sy_conversion_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'The number has no exact floating point representation' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

  METHOD conversion_no_date.

    DATA lx_error TYPE REF TO cx_sy_conversion_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_conversion_no_date.
      CATCH cx_sy_conversion_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'The value is not a valid date' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

  METHOD conversion_no_raw.

    DATA lx_error TYPE REF TO cx_sy_conversion_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_conversion_no_raw.
      CATCH cx_sy_conversion_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'The value is not a valid hexadecimal number' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

  METHOD conversion_no_time.

    DATA lx_error TYPE REF TO cx_sy_conversion_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_conversion_no_time.
      CATCH cx_sy_conversion_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'The value is not a valid time' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

  METHOD conversion_not_supported.

    DATA lx_error TYPE REF TO cx_sy_conversion_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_conversion_not_supported.
      CATCH cx_sy_conversion_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'There is no conversion between these types' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

  METHOD conversion_rounding.

    DATA lx_error TYPE REF TO cx_sy_conversion_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_conversion_rounding.
      CATCH cx_sy_conversion_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'The exact result would have to be rounded' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

  METHOD conversion_src_too_short.

    DATA lx_error TYPE REF TO cx_sy_conversion_error.

    TRY.
        RAISE EXCEPTION TYPE cx_sy_conversion_src_too_short.
      CATCH cx_sy_conversion_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals(
          act = lx_error->get_text( )
          exp = 'The source value is too short for the target type' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_bound( lx_error ).

  ENDMETHOD.

ENDCLASS.
