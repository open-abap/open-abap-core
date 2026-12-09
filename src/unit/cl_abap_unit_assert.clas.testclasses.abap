CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS initial FOR TESTING RAISING cx_static_check.
    METHODS initial_ref FOR TESTING RAISING cx_static_check.
    METHODS initial_numbers FOR TESTING RAISING cx_static_check.
    METHODS initial_date FOR TESTING RAISING cx_static_check.
    METHODS initial_hex FOR TESTING RAISING cx_static_check.
    METHODS equals FOR TESTING RAISING cx_static_check.
    METHODS equals_date FOR TESTING RAISING cx_static_check.
    METHODS equals_table FOR TESTING RAISING cx_static_check.
    METHODS equals_hashed FOR TESTING RAISING cx_static_check.
    METHODS equals_hashed_two_rows FOR TESTING RAISING cx_static_check.
    METHODS equals_tol FOR TESTING RAISING cx_static_check.
    METHODS equals_tol_fail FOR TESTING RAISING cx_static_check.
    METHODS differs FOR TESTING RAISING cx_static_check.
    METHODS differs_fails_when_equal FOR TESTING RAISING cx_static_check.
    METHODS cp1 FOR TESTING RAISING cx_static_check.
    METHODS cp2 FOR TESTING RAISING cx_static_check.
    METHODS cp3 FOR TESTING RAISING cx_static_check.
    METHODS char_eq_string FOR TESTING RAISING cx_static_check.
    METHODS decfloat34_eq FOR TESTING RAISING cx_static_check.
    METHODS decfloat34_ne FOR TESTING RAISING cx_static_check.
    METHODS decfloat34_int FOR TESTING RAISING cx_static_check.
    METHODS numc_eq FOR TESTING RAISING cx_static_check.
    METHODS numc_eq2 FOR TESTING RAISING cx_static_check.
    METHODS char_n_pack FOR TESTING RAISING cx_static_check.
    METHODS int8_eq_int8 FOR TESTING RAISING cx_static_check.
    METHODS int8_eq_5 FOR TESTING RAISING cx_static_check.
    METHODS refs_positive FOR TESTING RAISING cx_static_check.
    METHODS refs_negative FOR TESTING RAISING cx_static_check.
    METHODS float_zero FOR TESTING RAISING cx_static_check.
    METHODS float_55 FOR TESTING RAISING cx_static_check.
    METHODS packed_eq_str FOR TESTING RAISING cx_static_check.
    METHODS non_compareable1 FOR TESTING RAISING cx_static_check.
    METHODS non_compareable2 FOR TESTING RAISING cx_static_check.
    METHODS non_compareable3 FOR TESTING RAISING cx_static_check.
    METHODS non_compareable4 FOR TESTING RAISING cx_static_check.
    METHODS non_compareable5 FOR TESTING RAISING cx_static_check.
    METHODS non_compareable6 FOR TESTING RAISING cx_static_check.
    METHODS zero_tol FOR TESTING RAISING cx_static_check.
    METHODS table_contains FOR TESTING RAISING cx_static_check.
    METHODS table_contains_structure FOR TESTING RAISING cx_static_check.
    METHODS table_contains_fail FOR TESTING RAISING cx_static_check.
    METHODS table_contains_empty FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD table_contains.
    DATA tab TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    APPEND `foo` TO tab.
    APPEND `bar` TO tab.
    cl_abap_unit_assert=>assert_table_contains(
      line  = `bar`
      table = tab ).
  ENDMETHOD.

  METHOD table_contains_structure.
    TYPES: BEGIN OF ty_row,
             key   TYPE i,
             value TYPE string,
           END OF ty_row.
    DATA tab TYPE HASHED TABLE OF ty_row WITH UNIQUE KEY key.
    DATA row TYPE ty_row.
    row-key = 1.
    row-value = `one`.
    INSERT row INTO TABLE tab.
    row-key = 2.
    row-value = `two`.
    INSERT row INTO TABLE tab.
    cl_abap_unit_assert=>assert_table_contains(
      line  = row
      table = tab ).
  ENDMETHOD.

  METHOD table_contains_fail.
    DATA tab TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lx_assert TYPE REF TO kernel_cx_assert.
    APPEND `foo` TO tab.
    TRY.
        cl_abap_unit_assert=>assert_table_contains(
          line  = `bar`
          table = tab ).
        ASSERT 1 = 2.
      CATCH kernel_cx_assert INTO lx_assert.
        cl_abap_unit_assert=>assert_char_cp(
          act = lx_assert->msg
          exp = '*bar*' ).
    ENDTRY.
  ENDMETHOD.

  METHOD table_contains_empty.
    DATA tab TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    TRY.
        cl_abap_unit_assert=>assert_table_contains(
          line  = 1
          table = tab ).
        ASSERT 1 = 2.
      CATCH kernel_cx_assert ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD zero_tol.
    cl_abap_unit_assert=>assert_equals(
      exp = 0
      act = 0
      tol = 0 ).
  ENDMETHOD.

  METHOD char_n_pack.
    TYPES total TYPE p LENGTH 3 DECIMALS 2.
    DATA val TYPE total.
    val = '15.2'.
    cl_abap_unit_assert=>assert_equals(
      exp = '15.2'
      act = val ).
  ENDMETHOD.

  METHOD equals_tol.
    CONSTANTS pi TYPE f VALUE '3.14159265359'.
    DATA degrees TYPE f.
    DATA radians TYPE f.
    degrees = 180.
    radians = ( degrees * pi ) / 180.
    cl_abap_unit_assert=>assert_equals(
      exp = pi
      act = radians
      tol = `0.000000000000001` ).
  ENDMETHOD.

  METHOD equals_tol_fail.
    DATA lx_assert TYPE REF TO kernel_cx_assert.

    TRY.
        cl_abap_unit_assert=>assert_equals(
          exp = 2
          act = 1
          tol = `0.5` ).
        ASSERT 1 = 2.
      CATCH kernel_cx_assert INTO lx_assert.
        cl_abap_unit_assert=>assert_not_initial( lx_assert->msg ).
    ENDTRY.
  ENDMETHOD.

  METHOD cp1.
    cl_abap_unit_assert=>assert_char_cp(
      act = 'foobar'
      exp = '*oo*' ).
  ENDMETHOD.

  METHOD cp2.
    cl_abap_unit_assert=>assert_char_cp(
      act = |hello\nfoobar\nmoo|
      exp = '*oo*' ).
  ENDMETHOD.

  METHOD cp3.
    DATA foo TYPE c LENGTH 200.
    foo = '\CLASS=LIF_TEST_TYPES\TYPE=FOO'.
    cl_abap_unit_assert=>assert_char_cp(
      act = foo
      exp = '*\TYPE=FOO' ).
  ENDMETHOD.

  METHOD initial_numbers.
    DATA foo TYPE i.
    DATA bar TYPE f.
    cl_abap_unit_assert=>assert_equals(
      act = foo
      exp = bar ).
  ENDMETHOD.

  METHOD initial_hex.
    DATA var1 TYPE x LENGTH 2.
    DATA var2 TYPE c LENGTH 4.
    var1 = '0000'.
    var2 = '0000'.
    cl_abap_unit_assert=>assert_equals(
      act = var1
      exp = var2 ).
  ENDMETHOD.

  METHOD initial_date.
    DATA var1 TYPE d.
    var1 = ''.
    cl_abap_unit_assert=>assert_equals(
      act = var1
      exp = '' ).
  ENDMETHOD.

  METHOD initial.

    DATA foo TYPE string.
    cl_abap_unit_assert=>assert_initial( foo ).
    foo = 'abc'.
    cl_abap_unit_assert=>assert_not_initial( foo ).

  ENDMETHOD.

  METHOD initial_ref.

    DATA unit TYPE REF TO cl_abap_unit_assert.
    cl_abap_unit_assert=>assert_initial( unit ).
    CREATE OBJECT unit.
    cl_abap_unit_assert=>assert_not_initial( unit ).

  ENDMETHOD.

  METHOD equals.
    DATA bar TYPE i.
    cl_abap_unit_assert=>assert_equals( act = bar
                                        exp = bar ).
    bar = 2.
    cl_abap_unit_assert=>assert_equals( act = bar
                                        exp = bar ).

    cl_abap_unit_assert=>assert_equals( act = 2
                                        exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = 'hello'
                                        exp = 'hello' ).
  ENDMETHOD.

  METHOD equals_date.
    DATA lv_date1 TYPE d.
    DATA lv_date2 TYPE d.
    lv_date1 = sy-datum.
    lv_date2 = sy-datum.
    cl_abap_unit_assert=>assert_equals(
      act = lv_date1
      exp = lv_date2 ).
  ENDMETHOD.

  METHOD equals_table.
    DATA lt_tab1 TYPE string_table.
    DATA lt_tab2 TYPE string_table.
    APPEND 'foo' TO lt_tab1.
    APPEND 'foo' TO lt_tab2.
    cl_abap_unit_assert=>assert_equals(
      act = lt_tab1
      exp = lt_tab2 ).
  ENDMETHOD.

  METHOD equals_hashed.
    DATA lt_tab1 TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
    DATA lt_tab2 TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
    DATA lv_str TYPE string.
    lv_str = 'sdf'.
    INSERT lv_str INTO TABLE lt_tab1.
    INSERT lv_str INTO TABLE lt_tab2.
    cl_abap_unit_assert=>assert_equals(
      act = lt_tab1
      exp = lt_tab2 ).
  ENDMETHOD.

  METHOD equals_hashed_two_rows.
    DATA lt_tab1 TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
    DATA lt_tab2 TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
    DATA lv_str1 TYPE string.
    DATA lv_str2 TYPE string.
    lv_str1 = 'foo'.
    lv_str2 = 'bar'.
    INSERT lv_str1 INTO TABLE lt_tab1.
    INSERT lv_str2 INTO TABLE lt_tab1.
    INSERT lv_str1 INTO TABLE lt_tab2.
    INSERT lv_str2 INTO TABLE lt_tab2.
    cl_abap_unit_assert=>assert_equals(
      act = lt_tab1
      exp = lt_tab2 ).
  ENDMETHOD.

  METHOD differs_fails_when_equal.
    DATA lx_assert TYPE REF TO kernel_cx_assert.
    DATA lv_failed TYPE abap_bool.
    TRY.
        cl_abap_unit_assert=>assert_differs(
          act = 2
          exp = 2
          msg = 'same' ).
      CATCH kernel_cx_assert INTO lx_assert.
        lv_failed = abap_true.
        cl_abap_unit_assert=>assert_equals(
          act = lx_assert->msg
          exp = 'same' ).
    ENDTRY.
    cl_abap_unit_assert=>assert_true( lv_failed ).
  ENDMETHOD.

  METHOD differs.
    cl_abap_unit_assert=>assert_differs(
      act = 1
      exp = 2 ).
  ENDMETHOD.

  METHOD char_eq_string.
    DATA lv_char TYPE c LENGTH 10.
    DATA lv_string TYPE string.
    lv_char = 'hello'.
    lv_string = 'hello'.
    cl_abap_unit_assert=>assert_equals(
      act = lv_char
      exp = lv_string ).
  ENDMETHOD.

  METHOD decfloat34_eq.
    DATA d1 TYPE decfloat34.
    DATA d2 TYPE decfloat34.
    d1 = 1.
    d2 = 1.
    cl_abap_unit_assert=>assert_equals(
      act = d1
      exp = d2 ).
  ENDMETHOD.

  METHOD decfloat34_ne.
    DATA d1 TYPE decfloat34.
    DATA d2 TYPE decfloat34.
    d1 = 1.
    d2 = 2.
    cl_abap_unit_assert=>assert_differs(
      act = d1
      exp = d2 ).
  ENDMETHOD.

  METHOD decfloat34_int.
    DATA lv_int TYPE i.
    DATA lv_dec TYPE decfloat34.
    cl_abap_unit_assert=>assert_equals(
      act = lv_int
      exp = lv_dec ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_dec
      exp = lv_int ).
  ENDMETHOD.

  METHOD numc_eq.
    DATA lv_num TYPE n LENGTH 10.
    lv_num = 1.
    cl_abap_unit_assert=>assert_equals(
      exp = '0000000001'
      act = lv_num ).
  ENDMETHOD.

  METHOD numc_eq2.
    DATA numc TYPE n LENGTH 10.
    numc = 30.
    cl_abap_unit_assert=>assert_equals(
      exp = '30'
      act = numc ).
  ENDMETHOD.

  METHOD int8_eq_int8.
    DATA val1 TYPE int8.
    DATA val2 TYPE int8.
    val1 = 1.
    val2 = 1.
    cl_abap_unit_assert=>assert_equals(
      exp = val1
      act = val2 ).
  ENDMETHOD.

  METHOD int8_eq_5.
    DATA val1 TYPE int8.
    val1 = 5.
    cl_abap_unit_assert=>assert_equals(
      exp = val1
      act = 5 ).
  ENDMETHOD.

  METHOD refs_positive.
    DATA int1 TYPE i.
    DATA int2 TYPE i.
    DATA ref1 TYPE REF TO i.
    DATA ref2 TYPE REF TO i.

    int1 = 5.
    int2 = 5.
    GET REFERENCE OF int1 INTO ref1.
    GET REFERENCE OF int2 INTO ref2.

    cl_abap_unit_assert=>assert_equals(
      act = ref1
      exp = ref2 ).
  ENDMETHOD.

  METHOD refs_negative.
    DATA int1 TYPE i.
    DATA int2 TYPE i.
    DATA ref1 TYPE REF TO i.
    DATA ref2 TYPE REF TO i.

    int1 = 5.
    int2 = 7.
    GET REFERENCE OF int1 INTO ref1.
    GET REFERENCE OF int2 INTO ref2.

    cl_abap_unit_assert=>assert_differs(
      act = ref1
      exp = ref2 ).
  ENDMETHOD.

  METHOD float_zero.

    DATA lv_f TYPE f.

    cl_abap_unit_assert=>assert_equals(
      act = lv_f
      exp = 0 ).

  ENDMETHOD.

  METHOD float_55.

    DATA lv_f TYPE f.

    lv_f = 55.
    cl_abap_unit_assert=>assert_equals(
      act = lv_f
      exp = 55 ).

  ENDMETHOD.

  METHOD packed_eq_str.

    DATA lv_act TYPE p LENGTH 13 DECIMALS 3.

    lv_act = '150.000'.

    cl_abap_unit_assert=>assert_equals(
      act = lv_act
      exp = '150.000' ).

  ENDMETHOD.

  METHOD non_compareable1.

    DATA lx_assert TYPE REF TO kernel_cx_assert.
    DATA val1 TYPE x LENGTH 2.
    DATA val2 TYPE xstring.

    TRY.
        cl_abap_unit_assert=>assert_equals(
          act = val1
          exp = val2 ).

        ASSERT 1 = 2.
      CATCH kernel_cx_assert INTO lx_assert.
        cl_abap_unit_assert=>assert_not_initial( lx_assert->msg ).
    ENDTRY.

  ENDMETHOD.

  METHOD non_compareable2.

    DATA lx_assert TYPE REF TO kernel_cx_assert.
    DATA val1 TYPE x LENGTH 2.
    DATA val2 TYPE xstring.

    TRY.
        cl_abap_unit_assert=>assert_differs(
          act = val1
          exp = val2 ).

        ASSERT 1 = 2.
      CATCH kernel_cx_assert INTO lx_assert.
        cl_abap_unit_assert=>assert_not_initial( lx_assert->msg ).
    ENDTRY.

  ENDMETHOD.

  METHOD non_compareable3.

    DATA lx_assert TYPE REF TO kernel_cx_assert.
    DATA val1 TYPE x LENGTH 2.
    DATA val2 TYPE xstring.
    val1 = '1234'.
    val2 = '1234'.

    TRY.
        cl_abap_unit_assert=>assert_equals(
          act = val1
          exp = val2 ).

        ASSERT 1 = 2.
      CATCH kernel_cx_assert INTO lx_assert.
        cl_abap_unit_assert=>assert_not_initial( lx_assert->msg ).
    ENDTRY.

  ENDMETHOD.

  METHOD non_compareable4.

    DATA lx_assert TYPE REF TO kernel_cx_assert.
    DATA val1 TYPE x LENGTH 2.
    DATA val2 TYPE xstring.
    val1 = '1234'.
    val2 = '1234'.

    TRY.
        cl_abap_unit_assert=>assert_differs(
          act = val1
          exp = val2 ).

        ASSERT 1 = 2.
      CATCH kernel_cx_assert INTO lx_assert.
        cl_abap_unit_assert=>assert_not_initial( lx_assert->msg ).
    ENDTRY.

  ENDMETHOD.

  METHOD non_compareable5.

    DATA lx_assert TYPE REF TO kernel_cx_assert.
    DATA val1 TYPE x LENGTH 2.
    DATA val2 TYPE xstring.
    val1 = '1234'.
    val2 = '1234'.

    TRY.
        cl_abap_unit_assert=>assert_equals(
          act = val2
          exp = val1 ).

        ASSERT 1 = 2.
      CATCH kernel_cx_assert INTO lx_assert.
        cl_abap_unit_assert=>assert_not_initial( lx_assert->msg ).
    ENDTRY.

  ENDMETHOD.

  METHOD non_compareable6.

    DATA lx_assert TYPE REF TO kernel_cx_assert.
    DATA val1 TYPE x LENGTH 2.
    DATA val2 TYPE xstring.
    val1 = '1234'.
    val2 = '1234'.

    TRY.
        cl_abap_unit_assert=>assert_differs(
          act = val2
          exp = val1 ).

        ASSERT 1 = 2.
      CATCH kernel_cx_assert INTO lx_assert.
        cl_abap_unit_assert=>assert_not_initial( lx_assert->msg ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
