CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS scale_decimals FOR TESTING RAISING cx_static_check.
    METHODS scale_trailing_zeros FOR TESTING RAISING cx_static_check.
    METHODS scale_integer FOR TESTING RAISING cx_static_check.
    METHODS scale_zero FOR TESTING RAISING cx_static_check.
    METHODS scale_negative FOR TESTING RAISING cx_static_check.
    METHODS scale_float FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD scale_decimals.
    DATA lv_value TYPE decfloat34.
    lv_value = '1.23'.
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_math=>get_scale_normalized( lv_value )
      exp = 2 ).
  ENDMETHOD.

  METHOD scale_trailing_zeros.
    DATA lv_value TYPE p LENGTH 10 DECIMALS 4.
    lv_value = '1.2300'.
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_math=>get_scale_normalized( lv_value )
      exp = 2 ).
  ENDMETHOD.

  METHOD scale_integer.
    DATA lv_value TYPE decfloat34.
    lv_value = 1200.
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_math=>get_scale_normalized( lv_value )
      exp = -2 ).
  ENDMETHOD.

  METHOD scale_zero.
    DATA lv_value TYPE decfloat34.
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_math=>get_scale_normalized( lv_value )
      exp = 0 ).
  ENDMETHOD.

  METHOD scale_negative.
    DATA lv_value TYPE decfloat34.
    lv_value = '-0.005'.
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_math=>get_scale_normalized( lv_value )
      exp = 3 ).
  ENDMETHOD.

  METHOD scale_float.
    DATA lv_float TYPE f.
    lv_float = '2.5'.
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_math=>get_scale_normalized( val = lv_float )
      exp = 1 ).
  ENDMETHOD.

ENDCLASS.
