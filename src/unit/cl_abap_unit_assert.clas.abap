CLASS cl_abap_unit_assert DEFINITION PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS
      assert_equals
        IMPORTING
          act                     TYPE any
          exp                     TYPE any
          msg                     TYPE csequence OPTIONAL
          tol                     TYPE f OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS abort
      IMPORTING
        msg    TYPE csequence OPTIONAL
        detail TYPE csequence OPTIONAL
        quit   TYPE int1 DEFAULT 2 PREFERRED PARAMETER msg.

    CLASS-METHODS
      assert_differs
        IMPORTING
          act                     TYPE simple
          exp                     TYPE simple
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS
      assert_number_between
        IMPORTING
          lower                   TYPE numeric
          upper                   TYPE numeric
          number                  TYPE numeric
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS
      assert_not_initial
        IMPORTING
          act                     TYPE any
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS
      assert_initial
        IMPORTING
          act                     TYPE any
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

* huh?
    CLASS-METHODS
      skip
        IMPORTING
          msg    TYPE csequence
          detail TYPE csequence OPTIONAL.

    CLASS-METHODS
      fail
        IMPORTING
          msg    TYPE csequence OPTIONAL
          quit   TYPE i OPTIONAL
          level  TYPE i OPTIONAL
          detail TYPE csequence OPTIONAL
        PREFERRED PARAMETER msg.

    CLASS-METHODS
      assert_subrc
        IMPORTING
          exp                     TYPE i DEFAULT 0
          act                     TYPE i DEFAULT sy-subrc
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        PREFERRED PARAMETER act
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS
      assert_true
        IMPORTING
          act                     TYPE abap_bool
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS
      assert_false
        IMPORTING
          act                     TYPE abap_bool
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS
      assert_char_cp
        IMPORTING
          act                     TYPE clike
          exp                     TYPE clike
          msg                     TYPE string OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS
      assert_char_np
        IMPORTING
          act                     TYPE clike
          exp                     TYPE clike
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS
      assert_bound
        IMPORTING
          act                     TYPE any
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS
      assert_not_bound
        IMPORTING
          act                     TYPE any
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS
      assert_text_matches
        IMPORTING
          pattern                 TYPE csequence
          text                    TYPE csequence
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

    CLASS-METHODS
      assert_table_contains
        IMPORTING
          line                    TYPE any
          table                   TYPE ANY TABLE
          msg                     TYPE csequence OPTIONAL
          quit                    TYPE i OPTIONAL
          level                   TYPE i OPTIONAL
        RETURNING
          VALUE(assertion_failed) TYPE abap_bool.

  PRIVATE SECTION.
    CLASS-METHODS
      compare_tables
        IMPORTING
          act TYPE any
          exp TYPE any.

    CLASS-METHODS
      check_comparable
        IMPORTING
          act TYPE any
          exp TYPE any.

ENDCLASS.

CLASS cl_abap_unit_assert IMPLEMENTATION.

  METHOD compare_tables.

    DATA index    TYPE i.
    DATA type1    TYPE REF TO cl_abap_tabledescr.
    DATA type2    TYPE REF TO cl_abap_tabledescr.
    DATA lv_match TYPE abap_bool.

    FIELD-SYMBOLS <tab1> TYPE ANY TABLE.
    FIELD-SYMBOLS <row1> TYPE any.
    FIELD-SYMBOLS <tab2> TYPE ANY TABLE.
    FIELD-SYMBOLS <row2> TYPE any.
    FIELD-SYMBOLS <itab1> TYPE INDEX TABLE.
    FIELD-SYMBOLS <itab2> TYPE INDEX TABLE.

    IF lines( act ) <> lines( exp ).
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg = |Expected table to contain { lines( exp ) } rows, got { lines( act ) }|.
    ENDIF.

    ASSIGN act TO <tab1>.
    ASSIGN exp TO <tab2>.

    type1 ?= cl_abap_typedescr=>describe_by_data( act ).
    type2 ?= cl_abap_typedescr=>describe_by_data( exp ).
*    WRITE '@KERNEL console.dir(type1);'.
    IF type1->table_kind = cl_abap_tabledescr=>tablekind_hashed
        OR type2->table_kind = cl_abap_tabledescr=>tablekind_hashed.
      LOOP AT <tab1> ASSIGNING <row1>.
        lv_match = abap_false.
        LOOP AT <tab2> ASSIGNING <row2>.
          TRY.
              assert_equals(
                act = <row1>
                exp = <row2> ).
              lv_match = abap_true.
              EXIT. " current loop
            CATCH kernel_cx_assert.
          ENDTRY.
        ENDLOOP.
        IF lv_match = abap_false.
          RAISE EXCEPTION TYPE kernel_cx_assert
            EXPORTING
              msg = |Hashed table contents differs|.
        ENDIF.
      ENDLOOP.
    ELSE.
      ASSIGN act TO <itab1>.
      ASSIGN exp TO <itab2>.
      DO lines( act ) TIMES.
        index = sy-index.
        READ TABLE <itab1> INDEX index ASSIGNING <row1>.
        assert_subrc( ).
        READ TABLE <itab2> INDEX index ASSIGNING <row2>.
        assert_subrc( ).
        assert_equals(
          act = <row1>
          exp = <row2> ).
      ENDDO.
    ENDIF.

  ENDMETHOD.

  METHOD check_comparable.
    DATA type1 TYPE c LENGTH 1.
    DATA type2 TYPE c LENGTH 1.

    DESCRIBE FIELD act TYPE type1.
    DESCRIBE FIELD exp TYPE type2.

* fixed length hex (x) and xstring are not comparable
    IF ( type1 = 'X' AND type2 = 'y' )
        OR ( type1 = 'y' AND type2 = 'X' ).
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg = |Types are not comparable|.
    ENDIF.
  ENDMETHOD.

  METHOD assert_text_matches.
    DATA lv_match TYPE abap_bool.
    lv_match = boolc( contains(
      val   = text
      regex = pattern ) ).
    IF lv_match = abap_false.
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          expected = pattern
          actual   = text
          msg      = msg.
    ENDIF.
  ENDMETHOD.

  METHOD assert_table_contains.
    DATA lv_msg TYPE string.
    FIELD-SYMBOLS <row> TYPE any.

    LOOP AT table ASSIGNING <row>.
      TRY.
          assert_equals(
            act = <row>
            exp = line ).
          RETURN.
        CATCH kernel_cx_assert.
      ENDTRY.
    ENDLOOP.

    IF msg <> ''.
      lv_msg = msg.
    ELSE.
      lv_msg = |Expected table to contain line '{ lcl_dump=>to_string( line ) }'|.
    ENDIF.
    RAISE EXCEPTION TYPE kernel_cx_assert
      EXPORTING
        msg = lv_msg.
  ENDMETHOD.

  METHOD abort.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD assert_bound.
    IF act IS NOT BOUND.
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg = |Expected value to be bound|.
    ENDIF.
  ENDMETHOD.

  METHOD assert_not_bound.
    IF act IS BOUND.
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg = |Expected value to not be bound|.
    ENDIF.
  ENDMETHOD.

  METHOD assert_char_cp.
    IF act NP exp.
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          expected = exp
          actual   = act
          msg      = msg.
    ENDIF.
  ENDMETHOD.

  METHOD assert_char_np.
    IF act CP exp.
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg = |Actual: { act }|.
    ENDIF.
  ENDMETHOD.

  METHOD fail.
    RAISE EXCEPTION TYPE kernel_cx_assert
      EXPORTING
        msg = msg.
  ENDMETHOD.

  METHOD skip.
    RETURN.
  ENDMETHOD.

  METHOD assert_differs.
    DATA lv_msg TYPE string.
    check_comparable(
      act = act
      exp = exp ).
    TRY.
        assert_equals(
          act = act
          exp = exp ).
      CATCH kernel_cx_assert.
        RETURN.
    ENDTRY.
    " raised outside the TRY, whose CATCH would take it
    IF msg <> ''.
      lv_msg = msg.
    ELSE.
      lv_msg = |Expected different values|.
    ENDIF.
    RAISE EXCEPTION TYPE kernel_cx_assert
      EXPORTING
        msg      = lv_msg
        actual   = act
        expected = exp.
  ENDMETHOD.

  METHOD assert_true.
    DATA lv_msg TYPE string.

    IF act <> abap_true.
      IF msg <> ''.
        lv_msg = msg.
      ELSE.
        lv_msg = |Expected abap_true|.
      ENDIF.

      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg = lv_msg.
    ENDIF.
  ENDMETHOD.

  METHOD assert_false.
    DATA lv_msg TYPE string.

    IF act <> abap_false.
      IF msg <> ''.
        lv_msg = msg.
      ELSE.
        lv_msg = |Expected abap_false|.
      ENDIF.

      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg = lv_msg.
    ENDIF.
  ENDMETHOD.

  METHOD assert_equals.
    DATA type1  TYPE c LENGTH 1.
    DATA type2  TYPE c LENGTH 1.
    DATA diff   TYPE f.
    DATA lv_exp TYPE string.
    DATA lv_act TYPE string.
    DATA lv_msg TYPE string.
    DATA lv_exp_numc TYPE string.
    DATA lv_act_numc TYPE string.

    FIELD-SYMBOLS <act> TYPE any.
    FIELD-SYMBOLS <exp> TYPE any.

    check_comparable(
      act = act
      exp = exp ).

    DESCRIBE FIELD act TYPE type1.
    DESCRIBE FIELD exp TYPE type2.
    " WRITE '@KERNEL console.dir(type1.get());'.
    " WRITE '@KERNEL console.dir(type2.get());'.
    IF type1 CA 'CgyIFPDTXN8e'. " basic types
      IF type2 IS NOT INITIAL.
        IF type2 NA 'CgyIFPDTXN8e'.
          RAISE EXCEPTION TYPE kernel_cx_assert
            EXPORTING
              msg = |Unexpected types|.
        ENDIF.
      ENDIF.
    ELSEIF type1 IS NOT INITIAL AND type2 IS NOT INITIAL.
* else check the types are identical
      IF type1 <> type2.
        RAISE EXCEPTION TYPE kernel_cx_assert
          EXPORTING
            msg = |Unexpected types|.
      ENDIF.
    ENDIF.

    IF type1 = 'h'.
      compare_tables(
        act = act
        exp = exp ).
    ELSEIF tol IS NOT INITIAL.
      diff = exp - act.
*      WRITE '@KERNEL console.dir(tol);'.
*      WRITE '@KERNEL console.dir(diff);'.
      IF diff >= tol.
        RAISE EXCEPTION TYPE kernel_cx_assert
          EXPORTING
            msg = |Expected values to differ less than { tol }, got { diff }|.
      ENDIF.
    ELSEIF type1 = 'l'.
      ASSIGN act->* TO <act>.
      ASSIGN exp->* TO <exp>.
      assert_equals(
        act = <act>
        exp = <exp> ).
    ELSEIF ( type1 = 'N' AND type2 CA 'CgyN' )
        OR ( type2 = 'N' AND type1 CA 'Cgy' ).
      lv_act_numc = act.
      lv_exp_numc = exp.
      SHIFT lv_act_numc LEFT DELETING LEADING '0'.
      SHIFT lv_exp_numc LEFT DELETING LEADING '0'.
      IF lv_act_numc IS INITIAL.
        lv_act_numc = '0'.
      ENDIF.
      IF lv_exp_numc IS INITIAL.
        lv_exp_numc = '0'.
      ENDIF.
      IF lv_act_numc <> lv_exp_numc.
        lv_act = lcl_dump=>to_string( act ).
        lv_exp = lcl_dump=>to_string( exp ).
        IF msg <> ''.
          lv_msg = msg.
        ELSE.
          lv_msg = |Expected '{ lv_exp }', got '{ lv_act }'|.
        ENDIF.
        RAISE EXCEPTION TYPE kernel_cx_assert
          EXPORTING
            msg      = lv_msg
            actual   = lv_act
            expected = lv_exp.
      ENDIF.
    ELSEIF act <> exp.
      lv_act = lcl_dump=>to_string( act ).
      lv_exp = lcl_dump=>to_string( exp ).
      IF msg <> ''.
        lv_msg = msg.
      ELSE.
        lv_msg = |Expected '{ lv_exp }', got '{ lv_act }'|.
      ENDIF.
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg      = lv_msg
          actual   = lv_act
          expected = lv_exp.
    ENDIF.
  ENDMETHOD.

  METHOD assert_not_initial.
    DATA lv_msg TYPE string.
    IF act IS INITIAL.
      lv_msg = msg.
      IF lv_msg IS INITIAL.
        lv_msg = |Expected non initial value|.
      ENDIF.
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg = lv_msg.
    ENDIF.
  ENDMETHOD.

  METHOD assert_initial.
    DATA lv_msg TYPE string.
    IF act IS NOT INITIAL.
      lv_msg = msg.
      IF lv_msg IS INITIAL.
        lv_msg = |Expected initial value|.
      ENDIF.
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg = lv_msg.
    ENDIF.
  ENDMETHOD.

  METHOD assert_subrc.
    DATA lv_msg TYPE string.
    IF act <> exp.
      lv_msg = msg.
      IF lv_msg IS INITIAL.
        lv_msg = |Expected sy-subrc to equal { exp }, got { act }|.
      ENDIF.
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg = lv_msg.
    ENDIF.
  ENDMETHOD.

  METHOD assert_number_between.
    DATA lv_msg TYPE string.

    IF number < lower OR number > upper.
      lv_msg = msg.
      RAISE EXCEPTION TYPE kernel_cx_assert
        EXPORTING
          msg = lv_msg.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
