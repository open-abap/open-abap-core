CLASS ltcl_conv_in DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS convert FOR TESTING RAISING cx_static_check.
    METHODS utf8_codepage FOR TESTING RAISING cx_static_check.
    METHODS unknown_in FOR TESTING RAISING cx_static_check.
    METHODS unknown_out FOR TESTING RAISING cx_static_check.
    METHODS iso_8859_1 FOR TESTING RAISING cx_static_check.
    METHODS iso_8859_1_controls FOR TESTING RAISING cx_static_check.
    METHODS iso_8859_1_no_byte FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS ltcl_conv_in IMPLEMENTATION.

  METHOD utf8_codepage.
    DATA lv_codepage TYPE string.
    DATA lv_text     TYPE string.
    DATA lv_bytes    TYPE xstring.

    lv_codepage = cl_abap_codepage=>sap_codepage( 'UTF-8' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_codepage
      exp = '4110' ).

    lv_text = cl_abap_conv_codepage=>create_in( codepage = lv_codepage )->convert( 'E282AC' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_text
      exp = cl_abap_codepage=>convert_from( 'E282AC' ) ).
    lv_bytes = cl_abap_conv_codepage=>create_out( codepage = lv_codepage )->convert( lv_text ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_bytes
      exp = 'E282AC' ).
  ENDMETHOD.

  METHOD convert.

    DATA lv_xstr  TYPE xstring.
    DATA instance TYPE REF TO if_abap_conv_in.
    DATA char     TYPE c LENGTH 2.

    lv_xstr = '0041'.

    instance = cl_abap_conv_codepage=>create_in( codepage = 'UTF-16' ).

    CONCATENATE lv_xstr+1(1) lv_xstr(1) INTO lv_xstr IN BYTE MODE.

    char = instance->convert( source = lv_xstr ).

    cl_abap_unit_assert=>assert_equals(
      act = char
      exp = 'A ' ).

  ENDMETHOD.

  METHOD unknown_in.
    TRY.
        cl_abap_conv_codepage=>create_in( codepage = `NO-SUCH-CODE-PAGE` ).
        cl_abap_unit_assert=>fail( ).
      CATCH cx_parameter_invalid_range.
    ENDTRY.
  ENDMETHOD.

  METHOD unknown_out.
    TRY.
        cl_abap_conv_codepage=>create_out( codepage = `NO-SUCH-CODE-PAGE` ).
        cl_abap_unit_assert=>fail( ).
      CATCH cx_parameter_invalid_range.
    ENDTRY.
  ENDMETHOD.

  METHOD iso_8859_1.
    DATA lv_text  TYPE string.
    DATA lv_bytes TYPE xstring.

    lv_text = cl_abap_conv_codepage=>create_in( )->convert( 'C3A9' ).
    lv_bytes = cl_abap_conv_codepage=>create_out( codepage = `ISO-8859-1` )->convert( lv_text ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_bytes
      exp = 'E9' ).
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_conv_codepage=>create_in( codepage = `iso-8859-1` )->convert( lv_bytes )
      exp = lv_text ).
  ENDMETHOD.

  METHOD iso_8859_1_controls.
    DATA lv_bytes TYPE xstring.
    DATA lv_text TYPE string.

    lv_bytes = '418085919FE9'.
    lv_text = cl_abap_conv_codepage=>create_in( codepage = `ISO-8859-1` )->convert( lv_bytes ).
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_codepage=>convert_to( lv_text )
      exp = '41C280C285C291C29FC3A9' ).
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_conv_codepage=>create_out( codepage = `ISO-8859-1` )->convert( lv_text )
      exp = lv_bytes ).
  ENDMETHOD.

  METHOD iso_8859_1_no_byte.
* the euro sign is U+20AC, ISO-8859-1 has no byte for it
    DATA lv_text TYPE string.

    lv_text = cl_abap_conv_codepage=>create_in( )->convert( 'E282AC' ).
    TRY.
        cl_abap_conv_codepage=>create_out( codepage = `ISO-8859-1` )->convert( lv_text ).
        cl_abap_unit_assert=>fail( ).
      CATCH cx_sy_conversion_codepage.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
