CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS test1 FOR TESTING RAISING cx_static_check.
    METHODS string_table FOR TESTING RAISING cx_static_check.
    METHODS has_unique_key1 FOR TESTING RAISING cx_static_check.
    METHODS has_unique_key2 FOR TESTING RAISING cx_static_check.
    METHODS get_with_keys FOR TESTING RAISING cx_static_check.
    METHODS keydefkind_user FOR TESTING RAISING cx_static_check.
    METHODS keydefkind_default FOR TESTING RAISING cx_static_check.
    METHODS keydefkind_tableline FOR TESTING RAISING cx_static_check.
    METHODS tablekind_hashed FOR TESTING RAISING cx_static_check.
    METHODS get_with_keys_prim FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD string_table.
    DATA tab TYPE string_table.
* just test it doesnt dump,
    cl_abap_typedescr=>describe_by_data( tab ).
  ENDMETHOD.

  METHOD get_with_keys.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lt_keys  TYPE abap_table_keydescr_tab.
    DATA ls_key   LIKE LINE OF lt_keys.
    DATA lr_ref   TYPE REF TO data.

    FIELD-SYMBOLS <tab> TYPE ANY TABLE.

    ls_key-access_kind = cl_abap_tabledescr=>tablekind_std.
    ls_key-key_kind    = cl_abap_tabledescr=>keydefkind_default.
    ls_key-is_primary  = abap_true.
    APPEND ls_key TO lt_keys.

    lo_table = cl_abap_tabledescr=>get_with_keys(
      p_line_type = cl_abap_elemdescr=>get_i( )
      p_keys      = lt_keys ).

    cl_abap_unit_assert=>assert_not_initial( lo_table ).
    cl_abap_unit_assert=>assert_not_initial( lo_table->kind ).
    cl_abap_unit_assert=>assert_not_initial( lo_table->type_kind ).

    CREATE DATA lr_ref TYPE HANDLE lo_table.
    ASSIGN lr_ref->* TO <tab>.
    INSERT 2 INTO TABLE <tab>.
  ENDMETHOD.

  METHOD test1.

    DATA tab TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA type TYPE REF TO cl_abap_tabledescr.
    DATA row TYPE REF TO cl_abap_typedescr.

    type ?= cl_abap_typedescr=>describe_by_data( tab ).
    row = type->get_table_line_type( ).

    cl_abap_unit_assert=>assert_not_initial( row ).
*    WRITE '@KERNEL console.dir(row);'.
    cl_abap_unit_assert=>assert_equals(
      act = row->type_kind
      exp = cl_abap_typedescr=>typekind_int ).

  ENDMETHOD.

  METHOD has_unique_key1.
    DATA tab TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA tabledescr TYPE REF TO cl_abap_tabledescr.
    tabledescr ?= cl_abap_tabledescr=>describe_by_data( tab ).
    cl_abap_unit_assert=>assert_equals(
      act = tabledescr->has_unique_key
      exp = abap_false ).
  ENDMETHOD.

  METHOD has_unique_key2.
    DATA tab TYPE SORTED TABLE OF i WITH UNIQUE KEY table_line.
    DATA tabledescr TYPE REF TO cl_abap_tabledescr.
    tabledescr ?= cl_abap_tabledescr=>describe_by_data( tab ).
    cl_abap_unit_assert=>assert_equals(
      act = tabledescr->has_unique_key
      exp = abap_true ).
  ENDMETHOD.

  METHOD keydefkind_user.
    TYPES: BEGIN OF ts_field,
         name  TYPE string,
         value TYPE string,
       END OF ts_field.
    DATA lt_fields TYPE SORTED TABLE OF ts_field WITH UNIQUE KEY name.
    DATA table_descr TYPE REF TO cl_abap_tabledescr.

    table_descr ?= cl_abap_typedescr=>describe_by_data( lt_fields ).

    cl_abap_unit_assert=>assert_equals(
      act = table_descr->key_defkind
      exp = cl_abap_tabledescr=>keydefkind_user ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( table_descr->key )
      exp = 1 ).
  ENDMETHOD.

  METHOD keydefkind_default.
    TYPES: BEGIN OF ts_field,
             name  TYPE string,
             value TYPE string,
           END OF ts_field.
    DATA lt_fields TYPE STANDARD TABLE OF ts_field WITH DEFAULT KEY.
    DATA table_descr TYPE REF TO cl_abap_tabledescr.

    table_descr ?= cl_abap_typedescr=>describe_by_data( lt_fields ).

    cl_abap_unit_assert=>assert_equals(
      act = table_descr->key_defkind
      exp = cl_abap_tabledescr=>keydefkind_default ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( table_descr->key )
      exp = 2 ).
  ENDMETHOD.

  METHOD keydefkind_tableline.
    DATA tab TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.

    DATA table_descr TYPE REF TO cl_abap_tabledescr.

    table_descr ?= cl_abap_typedescr=>describe_by_data( tab ).

    cl_abap_unit_assert=>assert_equals(
      act = table_descr->key_defkind
      exp = cl_abap_tabledescr=>keydefkind_tableline ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( table_descr->key )
      exp = 1 ).
  ENDMETHOD.

  METHOD tablekind_hashed.
    DATA tab TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
    DATA table_descr TYPE REF TO cl_abap_tabledescr.
    table_descr ?= cl_abap_typedescr=>describe_by_data( tab ).
    cl_abap_unit_assert=>assert_equals(
      act = table_descr->table_kind
      exp = cl_abap_tabledescr=>tablekind_hashed ).
  ENDMETHOD.

  METHOD get_with_keys_prim.

    DATA lr_data  TYPE REF TO data.
    DATA lo_type  TYPE REF TO cl_abap_datadescr.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lt_keys  TYPE abap_table_keydescr_tab.
    DATA ls_row   TYPE t100.

    FIELD-SYMBOLS <ls_key>       LIKE LINE OF lt_keys.
    FIELD-SYMBOLS <ls_component> LIKE LINE OF <ls_key>-components.
    FIELD-SYMBOLS <lt_tab>       TYPE ANY TABLE.
    FIELD-SYMBOLS <ls_row>       TYPE any.

    APPEND INITIAL LINE TO lt_keys ASSIGNING <ls_key>.
    <ls_key>-access_kind = cl_abap_tabledescr=>tablekind_sorted.
    <ls_key>-key_kind    = cl_abap_tabledescr=>keydefkind_user.
    <ls_key>-is_primary  = abap_true.
    <ls_key>-is_unique   = abap_true.

    APPEND INITIAL LINE TO <ls_key>-components ASSIGNING <ls_component>.
    <ls_component>-name = 'SPRSL'.

    lo_type ?= cl_abap_structdescr=>describe_by_name( 'T100' ).

    lo_table = cl_abap_tabledescr=>get_with_keys(
      p_line_type = lo_type
      p_keys      = lt_keys ).

    CREATE DATA lr_data TYPE HANDLE lo_table.
    ASSIGN lr_data->* TO <lt_tab>.

    INSERT ls_row INTO TABLE <lt_tab>.
    cl_abap_unit_assert=>assert_subrc( ).

    READ TABLE <lt_tab> ASSIGNING <ls_row> FROM ls_row.
    cl_abap_unit_assert=>assert_subrc( ).

    ls_row-sprsl = 'E'.
    READ TABLE <lt_tab> ASSIGNING <ls_row> FROM ls_row.
    cl_abap_unit_assert=>assert_not_initial( sy-subrc ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_keys DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    TYPES ty_sorted TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
    TYPES ty_hashed TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
    TYPES ty_default TYPE STANDARD TABLE OF string WITH DEFAULT KEY.

    METHODS sorted_from_data FOR TESTING RAISING cx_static_check.
    METHODS hashed_from_data FOR TESTING RAISING cx_static_check.
    METHODS default_from_data FOR TESTING RAISING cx_static_check.
    METHODS from_create FOR TESTING RAISING cx_static_check.
    METHODS explicit_keys_kept FOR TESTING RAISING cx_static_check.
    METHODS key_components_character FOR TESTING RAISING cx_static_check.
    METHODS handle_sorted_sorts FOR TESTING RAISING cx_static_check.
    METHODS handle_sorted_unique FOR TESTING RAISING cx_static_check.
    METHODS handle_default_keeps_order FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS ltcl_keys IMPLEMENTATION.

  METHOD sorted_from_data.
    DATA lt_data  TYPE ty_sorted.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lt_keys  TYPE abap_table_keydescr_tab.
    DATA ls_key   LIKE LINE OF lt_keys.
    DATA ls_component LIKE LINE OF ls_key-components.

    lo_table ?= cl_abap_typedescr=>describe_by_data( lt_data ).
    lt_keys = lo_table->get_keys( ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( lt_keys )
      exp = 1 ).
    READ TABLE lt_keys INDEX 1 INTO ls_key.
    cl_abap_unit_assert=>assert_equals(
      act = ls_key-is_primary
      exp = abap_true ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_key-access_kind
      exp = cl_abap_tabledescr=>tablekind_sorted ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_key-is_unique
      exp = abap_true ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_key-key_kind
      exp = cl_abap_tabledescr=>keydefkind_tableline ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( ls_key-components )
      exp = 1 ).
    READ TABLE ls_key-components INDEX 1 INTO ls_component.
    cl_abap_unit_assert=>assert_equals(
      act = ls_component-name
      exp = 'TABLE_LINE' ).
  ENDMETHOD.

  METHOD hashed_from_data.
    DATA lt_data  TYPE ty_hashed.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lt_keys  TYPE abap_table_keydescr_tab.
    DATA ls_key   LIKE LINE OF lt_keys.

    lo_table ?= cl_abap_typedescr=>describe_by_data( lt_data ).
    lt_keys = lo_table->get_keys( ).

    READ TABLE lt_keys INDEX 1 INTO ls_key.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_key-access_kind
      exp = cl_abap_tabledescr=>tablekind_hashed ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_key-is_unique
      exp = abap_true ).
  ENDMETHOD.

  METHOD default_from_data.
    DATA lt_data  TYPE ty_default.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lt_keys  TYPE abap_table_keydescr_tab.
    DATA ls_key   LIKE LINE OF lt_keys.

    lo_table ?= cl_abap_typedescr=>describe_by_data( lt_data ).
    lt_keys = lo_table->get_keys( ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( lt_keys )
      exp = 1 ).
    READ TABLE lt_keys INDEX 1 INTO ls_key.
    cl_abap_unit_assert=>assert_equals(
      act = ls_key-access_kind
      exp = cl_abap_tabledescr=>tablekind_std ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_key-is_unique
      exp = abap_false ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_key-key_kind
      exp = cl_abap_tabledescr=>keydefkind_default ).
* the components of a default key are left to the runtime
    cl_abap_unit_assert=>assert_initial( ls_key-components ).
  ENDMETHOD.

  METHOD from_create.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lt_key   TYPE abap_keydescr_tab.
    DATA ls_name  LIKE LINE OF lt_key.
    DATA lt_keys  TYPE abap_table_keydescr_tab.
    DATA ls_key   LIKE LINE OF lt_keys.

    ls_name-name = 'TABLE_LINE'.
    APPEND ls_name TO lt_key.

    lo_table = cl_abap_tabledescr=>create(
      p_line_type  = cl_abap_elemdescr=>get_string( )
      p_table_kind = cl_abap_tabledescr=>tablekind_sorted
      p_unique     = abap_true
      p_key        = lt_key
      p_key_kind   = cl_abap_tabledescr=>keydefkind_user ).
    lt_keys = lo_table->get_keys( ).

    READ TABLE lt_keys INDEX 1 INTO ls_key.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_key-access_kind
      exp = cl_abap_tabledescr=>tablekind_sorted ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( ls_key-components )
      exp = 1 ).
  ENDMETHOD.

  METHOD explicit_keys_kept.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lt_keys  TYPE abap_table_keydescr_tab.
    DATA ls_key   LIKE LINE OF lt_keys.

    ls_key-access_kind = cl_abap_tabledescr=>tablekind_std.
    ls_key-key_kind    = cl_abap_tabledescr=>keydefkind_default.
    ls_key-is_primary  = abap_true.
    APPEND ls_key TO lt_keys.

    lo_table = cl_abap_tabledescr=>get_with_keys(
      p_line_type = cl_abap_elemdescr=>get_i( )
      p_keys      = lt_keys ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_table->get_keys( )
      exp = lt_keys ).
  ENDMETHOD.

  METHOD key_components_character.
    TYPES: BEGIN OF ty_row,
             field TYPE i,
             hiera TYPE i,
           END OF ty_row.

    DATA lv_fname TYPE c LENGTH 40.
    DATA ls_row TYPE ty_row.
    DATA lo_line TYPE REF TO cl_abap_datadescr.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lo_rtti TYPE REF TO cl_abap_tabledescr.
    DATA lr_data TYPE REF TO data.
    DATA lt_keys TYPE abap_table_keydescr_tab.
    DATA ls_key LIKE LINE OF lt_keys.
    DATA ls_component LIKE LINE OF ls_key-components.

    FIELD-SYMBOLS <lt_any> TYPE ANY TABLE.

    lv_fname = 'FIELD'.
    APPEND lv_fname TO ls_key-components.
    APPEND 'HIERA' TO ls_key-components.
    ls_key-is_primary = abap_true.
    ls_key-access_kind = cl_abap_tabledescr=>tablekind_sorted.
    ls_key-is_unique = abap_true.
    ls_key-key_kind = cl_abap_tabledescr=>keydefkind_user.
    APPEND ls_key TO lt_keys.

    lo_line ?= cl_abap_structdescr=>describe_by_data( ls_row ).
    lo_table = cl_abap_tabledescr=>get_with_keys(
      p_line_type = lo_line
      p_keys      = lt_keys ).
    CREATE DATA lr_data TYPE HANDLE lo_table.
    ASSIGN lr_data->* TO <lt_any>.

    ls_row-field = 1.
    ls_row-hiera = 1.
    INSERT ls_row INTO TABLE <lt_any>.
    cl_abap_unit_assert=>assert_subrc( ).
    ls_row-field = 2.
    ls_row-hiera = 2.
    INSERT ls_row INTO TABLE <lt_any>.
    cl_abap_unit_assert=>assert_subrc( ).

    lo_rtti ?= cl_abap_typedescr=>describe_by_data( <lt_any> ).
    lt_keys = lo_rtti->get_keys( ).
    READ TABLE lt_keys INDEX 1 INTO ls_key.
    cl_abap_unit_assert=>assert_subrc( ).
    READ TABLE ls_key-components INDEX 1 INTO ls_component.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_component-name
      exp = 'FIELD' ).
    READ TABLE ls_key-components INDEX 2 INTO ls_component.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_component-name
      exp = 'HIERA' ).
  ENDMETHOD.

  METHOD handle_sorted_sorts.
    DATA lt_data  TYPE ty_sorted.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lr_data  TYPE REF TO data.
    DATA lv_row   TYPE string.

    FIELD-SYMBOLS <lt_any> TYPE ANY TABLE.

    lo_table ?= cl_abap_typedescr=>describe_by_data( lt_data ).
    CREATE DATA lr_data TYPE HANDLE lo_table.
    ASSIGN lr_data->* TO <lt_any>.

    INSERT `Grace` INTO TABLE <lt_any>.
    INSERT `Ada` INTO TABLE <lt_any>.

    LOOP AT <lt_any> INTO lv_row.
      EXIT.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals(
      act = lv_row
      exp = `Ada` ).
  ENDMETHOD.

  METHOD handle_sorted_unique.
    DATA lt_data  TYPE ty_sorted.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lr_data  TYPE REF TO data.

    FIELD-SYMBOLS <lt_any> TYPE ANY TABLE.

    lo_table ?= cl_abap_typedescr=>describe_by_data( lt_data ).
    CREATE DATA lr_data TYPE HANDLE lo_table.
    ASSIGN lr_data->* TO <lt_any>.

    INSERT `Ada` INTO TABLE <lt_any>.
    cl_abap_unit_assert=>assert_subrc( ).
    INSERT `Ada` INTO TABLE <lt_any>.
    cl_abap_unit_assert=>assert_equals(
      act = sy-subrc
      exp = 4 ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( <lt_any> )
      exp = 1 ).
  ENDMETHOD.

  METHOD handle_default_keeps_order.
    DATA lt_data  TYPE ty_default.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
    DATA lr_data  TYPE REF TO data.
    DATA lv_row   TYPE string.

    FIELD-SYMBOLS <lt_any> TYPE ANY TABLE.

    lo_table ?= cl_abap_typedescr=>describe_by_data( lt_data ).
    CREATE DATA lr_data TYPE HANDLE lo_table.
    ASSIGN lr_data->* TO <lt_any>.

    INSERT `Grace` INTO TABLE <lt_any>.
    INSERT `Ada` INTO TABLE <lt_any>.
    INSERT `Ada` INTO TABLE <lt_any>.

    cl_abap_unit_assert=>assert_equals(
      act = lines( <lt_any> )
      exp = 3 ).
    LOOP AT <lt_any> INTO lv_row.
      EXIT.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals(
      act = lv_row
      exp = `Grace` ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_get DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PRIVATE SECTION.
    METHODS get_and_create_data FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_get IMPLEMENTATION.
  METHOD get_and_create_data.
    DATA lo_descr TYPE REF TO cl_abap_tabledescr.
    DATA lr_data  TYPE REF TO data.
    FIELD-SYMBOLS <lt_any> TYPE STANDARD TABLE.

    lo_descr = cl_abap_tabledescr=>get( p_line_type = cl_abap_elemdescr=>get_i( ) ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->table_kind
      exp = cl_abap_tabledescr=>tablekind_std ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->get_table_line_type( )->type_kind
      exp = cl_abap_typedescr=>typekind_int ).

    CREATE DATA lr_data TYPE HANDLE lo_descr.
    ASSIGN lr_data->* TO <lt_any>.
    APPEND 2 TO <lt_any>.
    cl_abap_unit_assert=>assert_equals(
      act = lines( <lt_any> )
      exp = 1 ).
  ENDMETHOD.
ENDCLASS.
