CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS get_ddic_fixed_values FOR TESTING RAISING cx_static_check.
    METHODS get_ddic_field FOR TESTING RAISING cx_static_check.
    METHODS get_ddic_field2 FOR TESTING RAISING cx_static_check.
    METHODS output_length_basic FOR TESTING RAISING cx_static_check.
    METHODS output_length_date FOR TESTING RAISING cx_static_check.
    METHODS output_length_time FOR TESTING RAISING cx_static_check.
    METHODS output_length_hex FOR TESTING RAISING cx_static_check.
    METHODS output_length_numc FOR TESTING RAISING cx_static_check.
    METHODS output_length_int FOR TESTING RAISING cx_static_check.
    METHODS output_length_float FOR TESTING RAISING cx_static_check.
    METHODS output_length_packed FOR TESTING RAISING cx_static_check.
    METHODS sylangu_mask1 FOR TESTING RAISING cx_static_check.
    METHODS sylangu_mask2 FOR TESTING RAISING cx_static_check.
    METHODS get_uctlong FOR TESTING RAISING cx_static_check.
    METHODS get_ddic_field_convexit FOR TESTING RAISING cx_static_check.
    METHODS get_ddic_field_datatype FOR TESTING RAISING cx_static_check.
    METHODS get_ddic_field_no_convexit FOR TESTING RAISING cx_static_check.
    METHODS get_ddic_field_text FOR TESTING RAISING cx_static_check.
    METHODS get_ddic_field_leng_ddic FOR TESTING RAISING cx_static_check.
    METHODS get_ddic_field_leng_builtin FOR TESTING RAISING cx_static_check.
    METHODS get_ddic_field_labels FOR TESTING RAISING cx_static_check.
    METHODS get_ddic_field_label_lengths FOR TESTING RAISING cx_static_check.
    METHODS get_ddic_field_no_labels FOR TESTING RAISING cx_static_check.
    METHODS get_p_basic FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD get_ddic_field_convexit.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies   TYPE dfies.
    DATA lv_langu   TYPE sy-langu.
    lo_element ?= cl_abap_typedescr=>describe_by_data( lv_langu ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-convexit
      exp = 'ISOLA' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-datatype
      exp = 'CHAR' ).
  ENDMETHOD.

  METHOD get_ddic_field_datatype.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies   TYPE dfies.
    DATA lv_date    TYPE d.
    DATA lv_int     TYPE i.
    lo_element ?= cl_abap_typedescr=>describe_by_data( lv_date ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-datatype
      exp = 'DATS' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-inttype
      exp = 'D' ).
    lo_element ?= cl_abap_typedescr=>describe_by_data( lv_int ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-datatype
      exp = 'INT4' ).
  ENDMETHOD.

  METHOD get_ddic_field_no_convexit.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies   TYPE dfies.
    lo_element ?= cl_abap_elemdescr=>describe_by_name( 'ABAP_BOOLEAN' ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_initial( ls_dfies-convexit ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-rollname
      exp = 'ABAP_BOOLEAN' ).
  ENDMETHOD.

  METHOD get_uctlong.
    DATA lo_descr TYPE REF TO cl_abap_elemdescr.
    lo_descr = cl_abap_elemdescr=>get_utclong( ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->type_kind
      exp = cl_abap_typedescr=>typekind_utclong ).
  ENDMETHOD.

  METHOD get_p_basic.
    DATA lo_descr TYPE REF TO cl_abap_elemdescr.
    lo_descr = cl_abap_elemdescr=>get_p(
      p_length   = 3
      p_decimals = 2 ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->type_kind
      exp = cl_abap_typedescr=>typekind_packed ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->length
      exp = 3 ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->decimals
      exp = 2 ).
  ENDMETHOD.

  METHOD sylangu_mask1.
    DATA typedescr TYPE REF TO cl_abap_typedescr.
    DATA elemdescr TYPE REF TO cl_abap_elemdescr.
    DATA langu TYPE sy-langu.
    typedescr = cl_abap_typedescr=>describe_by_data( langu ).
    elemdescr ?= typedescr.
    cl_abap_unit_assert=>assert_equals(
      act = elemdescr->edit_mask
      exp = '==ISOLA' ).
  ENDMETHOD.

  METHOD sylangu_mask2.
    DATA typedescr TYPE REF TO cl_abap_typedescr.
    DATA elemdescr TYPE REF TO cl_abap_elemdescr.
    TYPES ty TYPE sy-langu.
    DATA langu TYPE ty.
    typedescr = cl_abap_typedescr=>describe_by_data( langu ).
    elemdescr ?= typedescr.
    cl_abap_unit_assert=>assert_equals(
      act = elemdescr->edit_mask
      exp = '==ISOLA' ).
  ENDMETHOD.

  METHOD output_length_basic.
    DATA flag TYPE abap_bool.
    DATA descr TYPE REF TO cl_abap_elemdescr.
    descr ?= cl_abap_typedescr=>describe_by_data( flag ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->output_length
      exp = 1 ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->edit_mask
      exp = '' ).
  ENDMETHOD.

  METHOD output_length_date.
    DATA data TYPE d.
    DATA descr TYPE REF TO cl_abap_elemdescr.
    descr ?= cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->output_length
      exp = 8 ).
  ENDMETHOD.

  METHOD output_length_time.
    DATA data TYPE t.
    DATA descr TYPE REF TO cl_abap_elemdescr.
    descr ?= cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->output_length
      exp = 6 ).
  ENDMETHOD.

  METHOD output_length_hex.
    DATA data TYPE x LENGTH 2.
    DATA descr TYPE REF TO cl_abap_elemdescr.
    descr ?= cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->output_length
      exp = 4 ).
  ENDMETHOD.

  METHOD output_length_numc.
    DATA data TYPE n LENGTH 2.
    DATA descr TYPE REF TO cl_abap_elemdescr.
    descr ?= cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->output_length
      exp = 2 ).
  ENDMETHOD.

  METHOD output_length_int.
    DATA data TYPE i.
    DATA descr TYPE REF TO cl_abap_elemdescr.
    descr ?= cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->output_length
      exp = 11 ).
  ENDMETHOD.

  METHOD output_length_float.
    DATA data TYPE f.
    DATA descr TYPE REF TO cl_abap_elemdescr.
    descr ?= cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->length
      exp = 8 ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->output_length
      exp = 24 ).
  ENDMETHOD.

  METHOD output_length_packed.
    DATA data TYPE p LENGTH 8 DECIMALS 2.
    DATA descr TYPE REF TO cl_abap_elemdescr.
    descr ?= cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->length
      exp = 8 ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->output_length
      exp = 17 ).
  ENDMETHOD.

  METHOD get_ddic_fixed_values.

    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA li_values  TYPE cl_abap_elemdescr=>fixvalues.
    DATA ls_value   TYPE cl_abap_elemdescr=>fixvalue.
    lo_element ?= cl_abap_elemdescr=>describe_by_name( 'ABAP_BOOLEAN' ).
    li_values = lo_element->get_ddic_fixed_values( ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( li_values )
      exp = 2 ).

    READ TABLE li_values INDEX 2 INTO ls_value.
    cl_abap_unit_assert=>assert_equals(
      act = ls_value-low
      exp = 'X' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_value-option
      exp = 'EQ' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_value-ddlanguage
      exp = 'E' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_value-ddtext
      exp = 'True' ).

  ENDMETHOD.

  METHOD get_ddic_field.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies   TYPE dfies.
    lo_element ?= cl_abap_elemdescr=>describe_by_name( 'ABAP_BOOLEAN' ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-inttype
      exp = 'C' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-domname
      exp = 'ABAP_BOOLEAN' ).
  ENDMETHOD.

  METHOD get_ddic_field_text.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies   TYPE dfies.
    lo_element ?= cl_abap_elemdescr=>describe_by_name( 'ABAP_MSIZE' ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-fieldtext
      exp = 'Memory Size' ).
  ENDMETHOD.

  METHOD get_ddic_field_leng_ddic.
* LENG is the dictionary length in characters or digits, not the internal length in bytes
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies   TYPE dfies.

    lo_element ?= cl_abap_elemdescr=>describe_by_name( 'ABAP_BOOLEAN' ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-leng
      exp = 1 ).

    lo_element ?= cl_abap_elemdescr=>describe_by_name( 'TIMESTAMPL' ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-datatype
      exp = 'DEC' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-leng
      exp = 21 ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-decimals
      exp = 7 ).
  ENDMETHOD.

  METHOD get_ddic_field_leng_builtin.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies   TYPE dfies.
    DATA lv_char    TYPE c LENGTH 40.
    DATA lv_date    TYPE d.
    DATA lv_int     TYPE i.
    DATA lv_hex     TYPE x LENGTH 16.

    lo_element ?= cl_abap_typedescr=>describe_by_data( lv_char ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-leng
      exp = 40 ).

    lo_element ?= cl_abap_typedescr=>describe_by_data( lv_date ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-leng
      exp = 8 ).

    lo_element ?= cl_abap_typedescr=>describe_by_data( lv_int ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-leng
      exp = 10 ).

    lo_element ?= cl_abap_typedescr=>describe_by_data( lv_hex ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-leng
      exp = 16 ).
  ENDMETHOD.

  METHOD get_ddic_field_labels.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies   TYPE dfies.
    lo_element ?= cl_abap_elemdescr=>describe_by_name( 'PROGNAME' ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-fieldtext
      exp = 'ABAP Program Name' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-scrtext_s
      exp = 'Program' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-scrtext_m
      exp = 'Program Name' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-scrtext_l
      exp = 'ABAP Program Name' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-reptext
      exp = 'Program' ).
  ENDMETHOD.

  METHOD get_ddic_field_label_lengths.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies   TYPE dfies.
    lo_element ?= cl_abap_elemdescr=>describe_by_name( 'PROGNAME' ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-headlen
      exp = 40 ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-scrlen1
      exp = 10 ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-scrlen2
      exp = 20 ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-scrlen3
      exp = 40 ).
  ENDMETHOD.

  METHOD get_ddic_field_no_labels.
    DATA lo_element TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies   TYPE dfies.
    DATA lv_char    TYPE c LENGTH 10.
    lo_element ?= cl_abap_typedescr=>describe_by_data( lv_char ).
    ls_dfies = lo_element->get_ddic_field( ).
    cl_abap_unit_assert=>assert_initial( ls_dfies-scrtext_s ).
    cl_abap_unit_assert=>assert_initial( ls_dfies-scrtext_m ).
    cl_abap_unit_assert=>assert_initial( ls_dfies-scrtext_l ).
    cl_abap_unit_assert=>assert_initial( ls_dfies-reptext ).
    cl_abap_unit_assert=>assert_initial( ls_dfies-headlen ).
    cl_abap_unit_assert=>assert_initial( ls_dfies-scrlen1 ).
  ENDMETHOD.

  METHOD get_ddic_field2.
    DATA lo_addit TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies TYPE dfies.
    DATA ip_value TYPE d.
    lo_addit ?= cl_abap_typedescr=>describe_by_data( ip_value ).
    lo_addit->get_ddic_field(
      RECEIVING
        p_flddescr   = ls_dfies
      EXCEPTIONS
        not_found    = 1
        no_ddic_type = 2
        OTHERS       = 3 ).
    " cl_abap_unit_assert=>assert_equals(
    "   act = sy-subrc
    "   exp = 2 ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_get DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PRIVATE SECTION.
    METHODS get_x FOR TESTING RAISING cx_static_check.
    METHODS get_xstring FOR TESTING RAISING cx_static_check.
    METHODS get_decfloat34 FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_get IMPLEMENTATION.

  METHOD get_x.
    DATA lo_elem TYPE REF TO cl_abap_elemdescr.
    DATA lv_hex  TYPE x LENGTH 4.

    lo_elem = cl_abap_elemdescr=>get_x( 4 ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->type_kind
      exp = cl_abap_typedescr=>typekind_hex ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->length
      exp = 4 ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->applies_to_data( lv_hex )
      exp = abap_true ).
  ENDMETHOD.

  METHOD get_xstring.
    DATA lo_elem TYPE REF TO cl_abap_elemdescr.

    lo_elem = cl_abap_elemdescr=>get_xstring( ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->type_kind
      exp = cl_abap_typedescr=>typekind_xstring ).
  ENDMETHOD.

  METHOD get_decfloat34.
    DATA lo_elem TYPE REF TO cl_abap_elemdescr.

    lo_elem = cl_abap_elemdescr=>get_decfloat34( ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->type_kind
      exp = cl_abap_typedescr=>typekind_decfloat34 ).
  ENDMETHOD.

ENDCLASS.


CLASS ltcl_get_by_kind DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PRIVATE SECTION.
    METHODS string FOR TESTING RAISING cx_static_check.
    METHODS char FOR TESTING RAISING cx_static_check.
    METHODS packed FOR TESTING RAISING cx_static_check.
    METHODS char_without_length FOR TESTING RAISING cx_static_check.
    METHODS not_elementary FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_get_by_kind IMPLEMENTATION.

  METHOD string.
    DATA lo_descr TYPE REF TO cl_abap_elemdescr.
    lo_descr ?= cl_abap_elemdescr=>get_by_kind( cl_abap_elemdescr=>typekind_string ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->type_kind
      exp = cl_abap_typedescr=>typekind_string ).
  ENDMETHOD.

  METHOD char.
    DATA lo_descr TYPE REF TO cl_abap_elemdescr.
    lo_descr = cl_abap_elemdescr=>get_by_kind( p_type_kind = cl_abap_elemdescr=>typekind_char
                                               p_length    = 5 ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->type_kind
      exp = cl_abap_typedescr=>typekind_char ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->output_length
      exp = 5 ).
  ENDMETHOD.

  METHOD packed.
    DATA lo_descr TYPE REF TO cl_abap_elemdescr.
    lo_descr = cl_abap_elemdescr=>get_by_kind( p_type_kind = cl_abap_elemdescr=>typekind_packed
                                               p_length    = 8
                                               p_decimals  = 2 ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->type_kind
      exp = cl_abap_typedescr=>typekind_packed ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->length
      exp = 8 ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->decimals
      exp = 2 ).
  ENDMETHOD.

  METHOD char_without_length.
    TRY.
        cl_abap_elemdescr=>get_by_kind( cl_abap_elemdescr=>typekind_char ).
        cl_abap_unit_assert=>fail( ).
      CATCH cx_parameter_invalid_range ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD not_elementary.
    TRY.
        cl_abap_elemdescr=>get_by_kind( cl_abap_elemdescr=>typekind_struct1 ).
        cl_abap_unit_assert=>fail( ).
      CATCH cx_parameter_invalid_range ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
