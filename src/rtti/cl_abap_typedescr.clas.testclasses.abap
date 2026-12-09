CLASS lcl_test DEFINITION.
ENDCLASS.
CLASS lcl_test IMPLEMENTATION.
ENDCLASS.

INTERFACE lif_test_types.
  TYPES element TYPE string.
  TYPES: BEGIN OF structure,
           element_1 TYPE i,
           element_2 TYPE element,
         END OF structure.
  TYPES table_structure TYPE STANDARD TABLE OF structure WITH DEFAULT KEY.

  TYPES foo TYPE char1.
  CONSTANTS: BEGIN OF c_foo,
               true TYPE foo VALUE abap_true,
             END OF c_foo.
ENDINTERFACE.

CLASS lcl_bool DEFINITION.
  PUBLIC SECTION.
    TYPES ty_char1 TYPE c LENGTH 1.
    TYPES bool TYPE ty_char1.
    CONSTANTS:
      BEGIN OF c_bool,
        true  TYPE bool VALUE `X`,
        false TYPE bool VALUE ``,
      END OF  c_bool.

ENDCLASS.
CLASS lcl_bool IMPLEMENTATION.
ENDCLASS.

CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS typekind_int FOR TESTING.
    METHODS describe_by_name_absolute FOR TESTING.
    METHODS typekind_char FOR TESTING.
    METHODS typekind_structure1 FOR TESTING.
    METHODS typekind_structure2 FOR TESTING.
    METHODS typekind_xstring FOR TESTING.
    METHODS typekind_string FOR TESTING.
    METHODS typekind_date FOR TESTING.
    METHODS typekind_time FOR TESTING.
    METHODS typekind_dref FOR TESTING.
    METHODS typekind_numc FOR TESTING.
    METHODS typekind_hex FOR TESTING.
    METHODS typekind_int8 FOR TESTING.
    METHODS typekind_utclong FOR TESTING.
    METHODS typekind_float FOR TESTING.
    METHODS typekind_decfloat34 FOR TESTING.
    METHODS typekind_oref FOR TESTING.
    METHODS kind_elem FOR TESTING.
    METHODS kind_table FOR TESTING.
    METHODS kind_table_hashed FOR TESTING.
    METHODS field_symbol FOR TESTING.
    METHODS typekind_packed FOR TESTING.
    METHODS abap_bool_absolute FOR TESTING.
    METHODS abap_true_absolute FOR TESTING.
    METHODS xsdboolean_absolute FOR TESTING.
    METHODS timestampl_absolute FOR TESTING.
    METHODS class_type_absolute FOR TESTING.
    METHODS describe_by_name_datum FOR TESTING RAISING cx_static_check.
    METHODS describe_by_name_msgv FOR TESTING RAISING cx_static_check.
    METHODS describe_by_name_progname FOR TESTING RAISING cx_static_check.
    METHODS describe_by_name_vbeln FOR TESTING RAISING cx_static_check.
    METHODS describe_by_data_vbeln FOR TESTING RAISING cx_static_check.
    METHODS describe_by_name_ersda FOR TESTING RAISING cx_static_check.
    METHODS describe_by_name_t000 FOR TESTING.
    METHODS describe_by_name_t000_space FOR TESTING.
    METHODS describe_by_name_not_found FOR TESTING.
    METHODS get_relative_name FOR TESTING.
    METHODS get_relative_name_timestamp FOR TESTING.
    METHODS get_relative_name_lif FOR TESTING.
    METHODS get_relative_name_table FOR TESTING.
    METHODS describe_by_object_ref FOR TESTING.
    METHODS describe_by_object_ref2 FOR TESTING.
    METHODS describe_by_object_empty FOR TESTING.
    METHODS describe_by_data_ref_str FOR TESTING.
    METHODS describe_by_name_empty FOR TESTING.

    METHODS is_ddic_type_true1 FOR TESTING.
    METHODS is_ddic_type_true2 FOR TESTING.
    METHODS is_ddic_type_false FOR TESTING.

    METHODS constant_field_absolute FOR TESTING.
    METHODS structure_field_absolute FOR TESTING.
    METHODS unnamed_type FOR TESTING.
    METHODS describe_by_dashed FOR TESTING.
    METHODS structure_absolute FOR TESTING.
    METHODS dref_bound_referenced_type FOR TESTING.
    METHODS dref_unbound_referenced_type FOR TESTING.

    METHODS tab_length FOR TESTING.
    METHODS identical_refs1 FOR TESTING.
    METHODS identical_refs2 FOR TESTING.
    METHODS identical_refs3 FOR TESTING.
    METHODS identical_refs4 FOR TESTING.

    METHODS absolute_name_bool FOR TESTING.
    METHODS include_alias_with_tab FOR TESTING.

    METHODS describe_by_data_ref_ref FOR TESTING.
    METHODS describe_by_data_ref_initial FOR TESTING.
    METHODS describe_by_data_ref_receiving FOR TESTING.
    METHODS describe_by_name_receiving FOR TESTING.
    METHODS describe_by_name_receiving_nf FOR TESTING.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.
  METHOD include_alias_with_tab.
    TYPES: BEGIN OF lty_inner,
             x TYPE string,
           END OF lty_inner.

    " Table type as a direct field (must appear BEFORE the INCLUDE)
    TYPES lty_tab TYPE STANDARD TABLE OF string WITH DEFAULT KEY.

    " The trigger structure:
    "   MY_TABLE   (as_include = ' ')  <- table, processed first -> stale SYMB-VALUE
    "   INNER_ALIAS (as_include = 'X') <- skipped by first block when include_aliases=F
    "                                     second block uses stale SYMB-VALUE as DATA
    TYPES: BEGIN OF lty_outer,
             my_table TYPE lty_tab.
      INCLUDE TYPE lty_inner AS inner_alias RENAMING WITH SUFFIX _sfx.
    TYPES END OF lty_outer.

    DATA: ls        TYPE lty_outer,
          lo_descr  TYPE REF TO cl_abap_structdescr,
          lt_comps  TYPE cl_abap_structdescr=>component_table,
          lr_data   TYPE REF TO data,
          lv_subrc  TYPE sy-subrc.

    FIELD-SYMBOLS: <comp> LIKE LINE OF lt_comps,
                   <fs>   TYPE any.

    lo_descr ?= cl_abap_typedescr=>describe_by_data( ls ).
    lt_comps  = lo_descr->get_components( ).
    GET REFERENCE OF ls INTO lr_data.

    " Walk every component the same way the JSON serialiser does.
    " For the INNER_ALIAS component (as_include='X') this previously crashed.
    LOOP AT lt_comps ASSIGNING <comp>.
      UNASSIGN <fs>.
      ASSIGN lr_data->(<comp>-name) TO <fs>.
      " We just need this NOT to throw; sy-subrc can be 0 or 4.
      lv_subrc = sy-subrc.
    ENDLOOP.
  ENDMETHOD.

  METHOD dref_unbound_referenced_type.
    " Reproduce: describe_by_data on an UNBOUND TYPE REF TO DATA
    " get_referenced_type() should return initial (no specific type known)
    " Previously returned CHAR4 placeholder from DataReference constructor

    DATA lr_data  TYPE REF TO data.
    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    DATA lo_ref   TYPE REF TO cl_abap_refdescr.
    DATA lo_reftyp TYPE REF TO cl_abap_typedescr.

    " lr_data is unbound (no GET REFERENCE)
    lo_descr = cl_abap_typedescr=>describe_by_data( lr_data ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->type_kind
      exp = cl_abap_typedescr=>typekind_dref
      msg = 'type_kind should be dref' ).

    lo_ref ?= lo_descr.
    lo_reftyp = lo_ref->get_referenced_type( ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_reftyp->kind
      exp = cl_abap_typedescr=>kind_elem ).
  ENDMETHOD.

  METHOD dref_bound_referenced_type.
    TYPES: BEGIN OF ts_line,
             value TYPE string,
           END OF ts_line.
    TYPES tt_lines TYPE STANDARD TABLE OF ts_line WITH NON-UNIQUE DEFAULT KEY.

    DATA lt_table  TYPE tt_lines.
    DATA lr_data   TYPE REF TO data.
    DATA lo_descr  TYPE REF TO cl_abap_typedescr.
    DATA lo_ref    TYPE REF TO cl_abap_refdescr.
    DATA lo_reftyp TYPE REF TO cl_abap_typedescr.

    GET REFERENCE OF lt_table INTO lr_data.

    lo_descr = cl_abap_typedescr=>describe_by_data( lr_data ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->type_kind
      exp = cl_abap_typedescr=>typekind_dref
      msg = 'type_kind should be dref' ).

    lo_ref ?= lo_descr.
    lo_reftyp = lo_ref->get_referenced_type( ).

    cl_abap_unit_assert=>assert_not_initial(
      act = lo_reftyp
      msg = 'referenced type should not be initial for bound dref' ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_reftyp->kind
      exp = cl_abap_typedescr=>kind_elem ).
  ENDMETHOD.

  METHOD is_ddic_type_true1.
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_typedescr=>describe_by_name( 'CHAR1' )->is_ddic_type( )
      exp = abap_true ).
  ENDMETHOD.

  METHOD describe_by_object_ref.
* just check it doesnt crash,
    cl_abap_typedescr=>describe_by_object_ref( me ).
  ENDMETHOD.

  METHOD describe_by_object_ref2.
    DATA ref TYPE REF TO if_ixml.
    DATA descr TYPE REF TO cl_abap_typedescr.
    ref = cl_ixml=>create( ).
    descr = cl_abap_typedescr=>describe_by_object_ref( ref ).
    cl_abap_unit_assert=>assert_equals(
      act = descr->absolute_name
      exp = '\CLASS=CL_IXML' ).
  ENDMETHOD.

  METHOD describe_by_object_empty.
    DATA ref TYPE REF TO lcl_test.
    DATA refdescr TYPE REF TO cl_abap_refdescr.
    DATA referenced TYPE REF TO cl_abap_typedescr.
    refdescr ?= cl_abap_typedescr=>describe_by_data( ref ).
    referenced = refdescr->get_referenced_type( ).
    cl_abap_unit_assert=>assert_equals(
      act = referenced->absolute_name
      exp = '\CLASS-POOL=CL_ABAP_TYPEDESCR\CLASS=LCL_TEST' ).
  ENDMETHOD.

  METHOD is_ddic_type_true2.
    DATA foo TYPE char1.
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_typedescr=>describe_by_data( foo )->is_ddic_type( )
      exp = abap_true ).
  ENDMETHOD.

  METHOD is_ddic_type_false.
    DATA foo TYPE c LENGTH 1.
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_typedescr=>describe_by_data( foo )->is_ddic_type( )
      exp = abap_false ).
  ENDMETHOD.

  METHOD get_relative_name.
    DATA lv_name TYPE string.
    lv_name = cl_abap_typedescr=>describe_by_name( 'DEVCLASS' )->get_relative_name( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_name
      exp = 'DEVCLASS' ).
  ENDMETHOD.

  METHOD get_relative_name_timestamp.
    DATA t       TYPE timestamp.
    DATA lv_name TYPE string.
    lv_name = cl_abap_typedescr=>describe_by_data( t )->get_relative_name( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_name
      exp = 'TIMESTAMP' ).
  ENDMETHOD.

  METHOD get_relative_name_lif.
    DATA data    TYPE lif_test_types=>element.
    DATA lv_name TYPE string.
*    WRITE '@KERNEL console.dir(data);'.
    lv_name = cl_abap_typedescr=>describe_by_data( data )->get_relative_name( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_name
      exp = 'ELEMENT' ).
  ENDMETHOD.

  METHOD get_relative_name_table.
    DATA data TYPE lif_test_types=>table_structure.
    DATA lv_name TYPE string.
    lv_name = cl_abap_typedescr=>describe_by_data( data )->get_relative_name( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_name
      exp = 'TABLE_STRUCTURE' ).
  ENDMETHOD.

  METHOD kind_elem.
    DATA lv_int TYPE i.
    DATA type TYPE REF TO cl_abap_typedescr.
    type = cl_abap_typedescr=>describe_by_data( lv_int ).
    cl_abap_unit_assert=>assert_equals(
      act = type->kind
      exp = cl_abap_typedescr=>kind_elem ).
  ENDMETHOD.

  METHOD kind_table.

    DATA tab TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA type TYPE REF TO cl_abap_typedescr.

    type = cl_abap_typedescr=>describe_by_data( tab ).

    cl_abap_unit_assert=>assert_equals(
      act = type->kind
      exp = cl_abap_typedescr=>kind_table ).

  ENDMETHOD.

  METHOD kind_table_hashed.

    DATA tab TYPE HASHED TABLE OF i WITH UNIQUE KEY table_line.
    DATA type TYPE REF TO cl_abap_typedescr.

    type = cl_abap_typedescr=>describe_by_data( tab ).

    cl_abap_unit_assert=>assert_equals(
      act = type->kind
      exp = cl_abap_typedescr=>kind_table ).

  ENDMETHOD.

  METHOD typekind_char.
    DATA cthing TYPE c LENGTH 3.
    DATA type TYPE REF TO cl_abap_typedescr.
    type = cl_abap_typedescr=>describe_by_data( cthing ).
    cl_abap_unit_assert=>assert_not_initial( type ).
    cl_abap_unit_assert=>assert_not_initial( type->type_kind ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_char ).
    cl_abap_unit_assert=>assert_equals(
      act = type->length
      exp = 6 ). " yes, UTF16 in internal representation
  ENDMETHOD.

  METHOD typekind_dref.
    DATA foo TYPE REF TO data.
    DATA type TYPE REF TO cl_abap_typedescr.
    type = cl_abap_typedescr=>describe_by_data( foo ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_dref ).
  ENDMETHOD.

  METHOD describe_by_name_absolute.
    DATA type TYPE REF TO cl_abap_typedescr.

    type = cl_abap_typedescr=>describe_by_name( '\TYPE=STRING' ).
    cl_abap_unit_assert=>assert_not_initial( type ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_string ).

    type = cl_abap_typedescr=>describe_by_name( '\TYPE-POOL=ABAP\TYPE=ABAP_BOOL' ).
    cl_abap_unit_assert=>assert_not_initial( type ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_char ).
  ENDMETHOD.

  METHOD typekind_int.
    DATA integer TYPE i.
    DATA type TYPE REF TO cl_abap_typedescr.
    type = cl_abap_typedescr=>describe_by_data( integer ).
    cl_abap_unit_assert=>assert_not_initial( type ).
    cl_abap_unit_assert=>assert_not_initial( type->type_kind ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_int ).
    cl_abap_unit_assert=>assert_equals(
      act = type->length
      exp = 4 ).
  ENDMETHOD.

  METHOD typekind_xstring.
    DATA data TYPE xstring.
    DATA type TYPE REF TO cl_abap_typedescr.

    type = cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_xstring ).
    cl_abap_unit_assert=>assert_equals(
      act = type->length
      exp = 8 ).
  ENDMETHOD.

  METHOD typekind_string.
    DATA data TYPE string.
    DATA type TYPE REF TO cl_abap_typedescr.

    type = cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_string ).
    cl_abap_unit_assert=>assert_equals(
      act = type->length
      exp = 8 ).
  ENDMETHOD.

  METHOD typekind_structure1.
    TYPES: BEGIN OF ty_struc,
             a TYPE x LENGTH 10,
             c TYPE i,
           END OF ty_struc.
    DATA ls_struc_act TYPE ty_struc.

    DATA type TYPE REF TO cl_abap_typedescr.

    type = cl_abap_typedescr=>describe_by_data( ls_struc_act ).
    cl_abap_unit_assert=>assert_not_initial( type ).
    cl_abap_unit_assert=>assert_not_initial( type->type_kind ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_struct1 ).
  ENDMETHOD.

  METHOD typekind_structure2.
    TYPES: BEGIN OF ty_struc,
             a TYPE string,
             c TYPE i,
           END OF ty_struc.
    DATA ls_struc_act TYPE ty_struc.

    DATA type TYPE REF TO cl_abap_typedescr.

    type = cl_abap_typedescr=>describe_by_data( ls_struc_act ).
    cl_abap_unit_assert=>assert_not_initial( type ).
    cl_abap_unit_assert=>assert_not_initial( type->type_kind ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_struct2 ).
  ENDMETHOD.

  METHOD field_symbol.
    DATA integer TYPE i.
    DATA type TYPE REF TO cl_abap_typedescr.
    FIELD-SYMBOLS <fs> TYPE i.
    ASSIGN integer TO <fs>.

    type = cl_abap_typedescr=>describe_by_data( <fs> ).
    cl_abap_unit_assert=>assert_not_initial( type ).
    cl_abap_unit_assert=>assert_not_initial( type->type_kind ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_int ).
  ENDMETHOD.

  METHOD typekind_date.
    DATA data TYPE d.
    DATA type TYPE REF TO cl_abap_typedescr.

    type = cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_date ).
    cl_abap_unit_assert=>assert_equals(
      act = type->length
      exp = 16 ).
  ENDMETHOD.

  METHOD typekind_time.
    DATA data TYPE t.
    DATA type TYPE REF TO cl_abap_typedescr.

    type = cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_time ).
    cl_abap_unit_assert=>assert_equals(
      act = type->length
      exp = 12 ).
  ENDMETHOD.

  METHOD typekind_hex.
    DATA data TYPE x LENGTH 4.
    DATA type TYPE REF TO cl_abap_typedescr.
    type = cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_hex ).
    cl_abap_unit_assert=>assert_equals(
      act = type->length
      exp = 4 ).
  ENDMETHOD.

  METHOD typekind_int8.
    DATA data TYPE int8.
    DATA type TYPE REF TO cl_abap_typedescr.
    type = cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_int8 ).
    cl_abap_unit_assert=>assert_equals(
      act = type->length
      exp = 8 ).
  ENDMETHOD.

  METHOD typekind_packed.
    DATA data TYPE p LENGTH 4 DECIMALS 2.
    DATA type TYPE REF TO cl_abap_typedescr.
    type = cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_packed ).
    cl_abap_unit_assert=>assert_equals(
      act = type->length
      exp = 4 ).
    cl_abap_unit_assert=>assert_equals(
      act = type->decimals
      exp = 2 ).
  ENDMETHOD.

  METHOD typekind_utclong.
    DATA data TYPE utclong.
    DATA type TYPE REF TO cl_abap_typedescr.
    type = cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_utclong ).
  ENDMETHOD.

  METHOD typekind_float.
    DATA data TYPE f.
    DATA type TYPE REF TO cl_abap_typedescr.
    type = cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_float ).
  ENDMETHOD.

  METHOD typekind_decfloat34.
    DATA data TYPE decfloat34.
    DATA type TYPE REF TO cl_abap_typedescr.
    type = cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_decfloat34 ).
  ENDMETHOD.

  METHOD typekind_oref.
    DATA ref TYPE REF TO cl_abap_codepage.
    DATA type TYPE REF TO cl_abap_typedescr.
    DATA refdescr TYPE REF TO cl_abap_refdescr.
    DATA sub TYPE REF TO cl_abap_typedescr.

    type = cl_abap_typedescr=>describe_by_data( ref ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_oref ).
    cl_abap_unit_assert=>assert_equals(
      act = type->kind
      exp = cl_abap_typedescr=>kind_ref ).
    refdescr ?= type.

    sub = refdescr->get_referenced_type( ).
    cl_abap_unit_assert=>assert_equals(
      act = sub->type_kind
      exp = cl_abap_typedescr=>typekind_class ).
    cl_abap_unit_assert=>assert_equals(
      act = sub->kind
      exp = cl_abap_typedescr=>kind_class ).
    cl_abap_unit_assert=>assert_equals(
      act = sub->absolute_name
      exp = '\CLASS=CL_ABAP_CODEPAGE' ).
    cl_abap_unit_assert=>assert_equals(
      act = sub->get_relative_name( )
      exp = 'CL_ABAP_CODEPAGE' ).
  ENDMETHOD.

  METHOD typekind_numc.
    DATA data TYPE n LENGTH 4.
    DATA type TYPE REF TO cl_abap_typedescr.
    type = cl_abap_typedescr=>describe_by_data( data ).
    cl_abap_unit_assert=>assert_equals(
      act = type->type_kind
      exp = cl_abap_typedescr=>typekind_num ).
    cl_abap_unit_assert=>assert_equals(
      act = type->length
      exp = 8 ).
  ENDMETHOD.

  METHOD abap_bool_absolute.
    DATA bool    TYPE abap_bool.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    lo_type = cl_abap_typedescr=>describe_by_data( bool ).
* this is checked in ajson(which is used by abapGit)
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->absolute_name
      exp = '\TYPE-POOL=ABAP\TYPE=ABAP_BOOL' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->get_relative_name( )
      exp = 'ABAP_BOOL' ).
  ENDMETHOD.

  METHOD abap_true_absolute.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    lo_type = cl_abap_typedescr=>describe_by_data( abap_true ).
* this is checked in ajson(which is used by abapGit)
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->absolute_name
      exp = '\TYPE-POOL=ABAP\TYPE=ABAP_BOOL' ).
  ENDMETHOD.

  METHOD class_type_absolute.
    DATA foo TYPE cl_abap_enumdescr=>member.
    DATA typedescr TYPE REF TO cl_abap_typedescr.
    typedescr = cl_abap_elemdescr=>describe_by_data( foo ).
    cl_abap_unit_assert=>assert_equals(
      act = typedescr->absolute_name
      exp = '\CLASS=CL_ABAP_ENUMDESCR\TYPE=MEMBER' ).
  ENDMETHOD.

  METHOD xsdboolean_absolute.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA lv_xsd TYPE xsdboolean.
    lo_type = cl_abap_typedescr=>describe_by_data( lv_xsd ).
* this is checked in ajson(which is used by abapGit)
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->absolute_name
      exp = '\TYPE=XSDBOOLEAN' ).
  ENDMETHOD.

  METHOD timestampl_absolute.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA lv_ts TYPE timestampl.
    lo_type = cl_abap_typedescr=>describe_by_data( lv_ts ).
* this is checked in ajson(which is used by abapGit)
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->absolute_name
      exp = '\TYPE=TIMESTAMPL' ).
  ENDMETHOD.

  METHOD describe_by_name_datum.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    lo_type = cl_abap_typedescr=>describe_by_name( 'DATUM' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->type_kind
      exp = cl_abap_typedescr=>typekind_date ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->absolute_name
      exp = '\TYPE=DATUM' ).
  ENDMETHOD.

  METHOD describe_by_name_msgv.
    DATA lt_names TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lv_name TYPE string.
    DATA lo_elem TYPE REF TO cl_abap_elemdescr.

    APPEND 'MSGV1' TO lt_names.
    APPEND 'MSGV2' TO lt_names.
    APPEND 'MSGV3' TO lt_names.
    APPEND 'MSGV4' TO lt_names.
    LOOP AT lt_names INTO lv_name.
      lo_elem ?= cl_abap_typedescr=>describe_by_name( lv_name ).
      cl_abap_unit_assert=>assert_equals(
        act = lo_elem->type_kind
        exp = cl_abap_typedescr=>typekind_char
        msg = lv_name ).
      cl_abap_unit_assert=>assert_equals(
        act = lo_elem->output_length
        exp = 50
        msg = lv_name ).
    ENDLOOP.
  ENDMETHOD.

  METHOD describe_by_name_progname.
    DATA lo_elem TYPE REF TO cl_abap_elemdescr.
    lo_elem ?= cl_abap_typedescr=>describe_by_name( 'PROGNAME' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->type_kind
      exp = cl_abap_typedescr=>typekind_char ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->output_length
      exp = 40 ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->absolute_name
      exp = '\TYPE=PROGNAME' ).
  ENDMETHOD.

  METHOD describe_by_name_vbeln.
    DATA lo_elem  TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies TYPE dfies.
    lo_elem ?= cl_abap_typedescr=>describe_by_name( 'VBELN' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->type_kind
      exp = cl_abap_typedescr=>typekind_char ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->output_length
      exp = 10 ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->absolute_name
      exp = '\TYPE=VBELN' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->edit_mask
      exp = '==ALPHA' ).
    ls_dfies = lo_elem->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-convexit
      exp = 'ALPHA' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-domname
      exp = 'VBELN' ).
  ENDMETHOD.

  METHOD describe_by_data_vbeln.
    DATA lv_vbeln TYPE vbeln.
    DATA lo_elem  TYPE REF TO cl_abap_elemdescr.
    DATA ls_dfies TYPE dfies.
    lo_elem ?= cl_abap_typedescr=>describe_by_data( lv_vbeln ).
    ls_dfies = lo_elem->get_ddic_field( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-rollname
      exp = 'VBELN' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_dfies-convexit
      exp = 'ALPHA' ).
  ENDMETHOD.

  METHOD describe_by_name_ersda.
    DATA lo_elem TYPE REF TO cl_abap_elemdescr.
    lo_elem ?= cl_abap_typedescr=>describe_by_name( 'ERSDA' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->type_kind
      exp = cl_abap_typedescr=>typekind_date ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_elem->absolute_name
      exp = '\TYPE=ERSDA' ).
  ENDMETHOD.

  METHOD describe_by_name_t000.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    lo_type = cl_abap_typedescr=>describe_by_name( 'T000' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->kind
      exp = cl_abap_typedescr=>kind_struct ).
  ENDMETHOD.

  METHOD describe_by_name_t000_space.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    lo_type = cl_abap_typedescr=>describe_by_name( 'T000 ' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->kind
      exp = cl_abap_typedescr=>kind_struct ).
  ENDMETHOD.

  METHOD describe_by_name_not_found.
    cl_abap_typedescr=>describe_by_name(
      EXPORTING
        p_name         = 'SDFSDFSDF'
      EXCEPTIONS
        type_not_found = 16 ).
    cl_abap_unit_assert=>assert_equals(
      act = sy-subrc
      exp = 16 ).
  ENDMETHOD.

  METHOD describe_by_name_empty.
    cl_abap_typedescr=>describe_by_name(
      EXPORTING
        p_name         = ''
      EXCEPTIONS
        type_not_found = 1 ).
    cl_abap_unit_assert=>assert_equals(
      act = sy-subrc
      exp = 1 ).
  ENDMETHOD.

  METHOD constant_field_absolute.
    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    lo_descr = cl_abap_typedescr=>describe_by_data( lif_test_types=>c_foo-true ).

    cl_abap_unit_assert=>assert_char_cp(
      act = lo_descr->absolute_name
      exp = '*\TYPE=FOO' ).
  ENDMETHOD.

  METHOD structure_field_absolute.

    TYPES: BEGIN OF ty_data,
             field TYPE lif_test_types=>foo,
           END OF ty_data.

    DATA ls_data TYPE ty_data.
    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    lo_descr = cl_abap_typedescr=>describe_by_data( ls_data-field ).

    cl_abap_unit_assert=>assert_char_cp(
      act = lo_descr->absolute_name
      exp = '*\TYPE=FOO' ).

  ENDMETHOD.

  METHOD unnamed_type.

    DATA lt_tab   TYPE STANDARD TABLE OF char1 WITH DEFAULT KEY.
    DATA lo_descr TYPE REF TO cl_abap_typedescr.

    lo_descr = cl_abap_typedescr=>describe_by_data( lt_tab ).

    cl_abap_unit_assert=>assert_text_matches(
      pattern = '\\TYPE=%_T\d\d\d\d\d\w\d\d\d\d\d\d\d\d\w\d\d\d\d\d\d\d\d\d\d'
      text    = lo_descr->absolute_name ).

  ENDMETHOD.

  METHOD describe_by_dashed.

    DATA lo_descr TYPE REF TO cl_abap_typedescr.

    lo_descr = cl_abap_typedescr=>describe_by_name( 'T100-ARBGB' ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_descr->type_kind
      exp = cl_abap_typedescr=>typekind_char ).

  ENDMETHOD.

  METHOD structure_absolute.
    TYPES: BEGIN OF ty_data,
             value1 TYPE string,
             value2 TYPE i,
             value3 TYPE f,
             value4 TYPE xstring,
             value5 TYPE t,
             value6 TYPE d,
             value7 TYPE x LENGTH 2,
             value8 TYPE c LENGTH 2,
           END OF ty_data.
    DATA ls_data   TYPE ty_data.
    DATA ls_row    TYPE abap_compdescr.
    DATA lo_struct TYPE REF TO cl_abap_structdescr.
    DATA lo_data   TYPE REF TO cl_abap_datadescr.

    lo_struct ?= cl_abap_typedescr=>describe_by_data( ls_data ).

    lo_data = lo_struct->get_component_type( 'VALUE1' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_data->absolute_name
      exp = '\TYPE=STRING' ).

    lo_data = lo_struct->get_component_type( 'VALUE2' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_data->absolute_name
      exp = '\TYPE=I' ).

    lo_data = lo_struct->get_component_type( 'VALUE3' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_data->absolute_name
      exp = '\TYPE=F' ).

    lo_data = lo_struct->get_component_type( 'VALUE4' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_data->absolute_name
      exp = '\TYPE=XSTRING' ).

    lo_data = lo_struct->get_component_type( 'VALUE5' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_data->absolute_name
      exp = '\TYPE=T' ).

    lo_data = lo_struct->get_component_type( 'VALUE6' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_data->absolute_name
      exp = '\TYPE=D' ).

    lo_data = lo_struct->get_component_type( 'VALUE7' ).
    cl_abap_unit_assert=>assert_text_matches(
      pattern = '\\TYPE=%_T\d\d\d\d\d\w\d\d\d\d\d\d\d\d\w\d\d\d\d\d\d\d\d\d\d'
      text    = lo_data->absolute_name ).

    lo_data = lo_struct->get_component_type( 'VALUE8' ).
    cl_abap_unit_assert=>assert_text_matches(
      pattern = '\\TYPE=%_T\d\d\d\d\d\w\d\d\d\d\d\d\d\d\w\d\d\d\d\d\d\d\d\d\d'
      text    = lo_data->absolute_name ).
  ENDMETHOD.

  METHOD describe_by_data_ref_str.

    DATA foo       TYPE REF TO data.
    DATA str       TYPE string.
    DATA refdescr  TYPE REF TO cl_abap_refdescr.
    DATA elemdescr TYPE REF TO cl_abap_elemdescr.

    str = 'Test'.
    GET REFERENCE OF str INTO foo.
    elemdescr ?= cl_abap_typedescr=>describe_by_data_ref( foo ).
    cl_abap_unit_assert=>assert_equals(
      act = elemdescr->type_kind
      exp = cl_abap_typedescr=>typekind_string ).

  ENDMETHOD.

  METHOD tab_length.
    TYPES: BEGIN OF ty_row,
             title TYPE string,
             value TYPE string,
             descr TYPE string,
           END OF ty_row.
    DATA t_tab TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.

    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_typedescr=>describe_by_data( t_tab )->length
      exp = 8 ).
  ENDMETHOD.

  METHOD absolute_name_bool.
    DATA descr TYPE REF TO cl_abap_typedescr.
    descr = cl_abap_typedescr=>describe_by_data( lcl_bool=>c_bool-true ).
    cl_abap_unit_assert=>assert_char_cp(
      act = descr->absolute_name
      exp = '*\TYPE=BOOL' ).
  ENDMETHOD.

  METHOD identical_refs1.
    DATA value TYPE i.
    DATA first_descriptor TYPE REF TO cl_abap_typedescr.
    DATA second_descriptor TYPE REF TO cl_abap_typedescr.
    first_descriptor = cl_abap_typedescr=>describe_by_data( value ).
    second_descriptor = cl_abap_typedescr=>describe_by_data( value ).
    cl_abap_unit_assert=>assert_equals(
      act = first_descriptor
      exp = second_descriptor ).
  ENDMETHOD.

  METHOD identical_refs2.
    TYPES ty TYPE c LENGTH 2.
    DATA t1 TYPE ty.
    DATA t2 TYPE ty.
    DATA ref1 TYPE REF TO cl_abap_typedescr.
    DATA ref2 TYPE REF TO cl_abap_typedescr.
    ref1 = cl_abap_typedescr=>describe_by_data( t1 ).
    ref2 = cl_abap_typedescr=>describe_by_data( t2 ).
    cl_abap_unit_assert=>assert_equals(
      act = ref1
      exp = ref2 ).
  ENDMETHOD.

  METHOD identical_refs3.
    DATA t1 TYPE c LENGTH 2.
    DATA t2 TYPE c LENGTH 2.
    DATA ref1 TYPE REF TO cl_abap_typedescr.
    DATA ref2 TYPE REF TO cl_abap_typedescr.
    ref1 = cl_abap_typedescr=>describe_by_data( t1 ).
    ref2 = cl_abap_typedescr=>describe_by_data( t2 ).
    cl_abap_unit_assert=>assert_equals(
      act = ref1
      exp = ref2 ).
  ENDMETHOD.

  METHOD identical_refs4.
    TYPES ty1 TYPE c LENGTH 2.
    TYPES ty2 TYPE c LENGTH 2.
    DATA t1 TYPE ty1.
    DATA t2 TYPE ty2.
    DATA ref1 TYPE REF TO cl_abap_typedescr.
    DATA ref2 TYPE REF TO cl_abap_typedescr.
    ref1 = cl_abap_typedescr=>describe_by_data( t1 ).
    ref2 = cl_abap_typedescr=>describe_by_data( t2 ).
    IF ref1 = ref2.
      cl_abap_unit_assert=>fail( ).
    ENDIF.
  ENDMETHOD.

  METHOD describe_by_data_ref_ref.
* a reference to a reference: the outer and the inner one are both
* data references, the inner target is not part of the type
    DATA mr_ref_ref TYPE REF TO data.
    DATA lo_ref     TYPE REF TO cl_abap_refdescr.
    FIELD-SYMBOLS <inner> TYPE REF TO data.
    FIELD-SYMBOLS <elem>  TYPE any.

    CREATE DATA mr_ref_ref TYPE REF TO data.
    ASSIGN mr_ref_ref->* TO <inner>.
    CREATE DATA <inner> TYPE string.
    ASSIGN <inner>->* TO <elem>.
    <elem> = `ref-ref`.

    lo_ref ?= cl_abap_typedescr=>describe_by_data_ref( mr_ref_ref ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_ref->kind
      exp = cl_abap_typedescr=>kind_ref ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_ref->type_kind
      exp = cl_abap_typedescr=>typekind_dref ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_ref->get_referenced_type( )->type_kind
      exp = cl_abap_typedescr=>typekind_data ).
  ENDMETHOD.

  METHOD describe_by_data_ref_initial.
    DATA lr_data TYPE REF TO data.
    DATA lo_type TYPE REF TO cl_abap_typedescr.

    cl_abap_typedescr=>describe_by_data_ref(
      EXPORTING
        p_data_ref           = lr_data
      RECEIVING
        p_descr_ref          = lo_type
      EXCEPTIONS
        reference_is_initial = 1
        OTHERS               = 2 ).
    cl_abap_unit_assert=>assert_equals(
      act = sy-subrc
      exp = 1 ).
    cl_abap_unit_assert=>assert_initial( lo_type ).
  ENDMETHOD.

  METHOD describe_by_data_ref_receiving.
    DATA lv_str  TYPE string.
    DATA lr_data TYPE REF TO data.
    DATA lo_type TYPE REF TO cl_abap_typedescr.

    GET REFERENCE OF lv_str INTO lr_data.
    cl_abap_typedescr=>describe_by_data_ref(
      EXPORTING
        p_data_ref           = lr_data
      RECEIVING
        p_descr_ref          = lo_type
      EXCEPTIONS
        reference_is_initial = 1
        OTHERS               = 2 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->type_kind
      exp = cl_abap_typedescr=>typekind_string ).
  ENDMETHOD.

  METHOD describe_by_name_receiving.
    DATA lo_type TYPE REF TO cl_abap_typedescr.

    cl_abap_typedescr=>describe_by_name(
      EXPORTING
        p_name         = 'T000'
      RECEIVING
        p_descr_ref    = lo_type
      EXCEPTIONS
        type_not_found = 1
        OTHERS         = 2 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->kind
      exp = cl_abap_typedescr=>kind_struct ).
  ENDMETHOD.

  METHOD describe_by_name_receiving_nf.
    DATA lo_type TYPE REF TO cl_abap_typedescr.

    cl_abap_typedescr=>describe_by_name(
      EXPORTING
        p_name         = 'SDFSDFSDF'
      RECEIVING
        p_descr_ref    = lo_type
      EXCEPTIONS
        type_not_found = 1
        OTHERS         = 2 ).
    cl_abap_unit_assert=>assert_equals(
      act = sy-subrc
      exp = 1 ).
    cl_abap_unit_assert=>assert_initial( lo_type ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_absolute_names DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PRIVATE SECTION.
    METHODS type_of_class FOR TESTING RAISING cx_static_check.
    METHODS type_of_interface FOR TESTING RAISING cx_static_check.
    METHODS xsequence_type_kind FOR TESTING RAISING cx_static_check.
    METHODS local_class_of_class_pool FOR TESTING RAISING cx_static_check.
    METHODS global_class FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_absolute_names IMPLEMENTATION.

  METHOD type_of_class.
    DATA lo_absolute TYPE REF TO cl_abap_typedescr.
    DATA lo_relative TYPE REF TO cl_abap_typedescr.

    lo_absolute = cl_abap_typedescr=>describe_by_name( '\CLASS=CL_ABAP_STRUCTDESCR\TYPE=COMPONENT_TABLE' ).
    lo_relative = cl_abap_typedescr=>describe_by_name( 'CL_ABAP_STRUCTDESCR=>COMPONENT_TABLE' ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_absolute->kind
      exp = cl_abap_typedescr=>kind_table ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_absolute->absolute_name
      exp = lo_relative->absolute_name ).
  ENDMETHOD.

  METHOD type_of_interface.
    DATA lo_type TYPE REF TO cl_abap_typedescr.

    lo_type = cl_abap_typedescr=>describe_by_name( '\INTERFACE=IF_WEB_HTTP_REQUEST\TYPE=NAME_VALUE_PAIR' ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_type->kind
      exp = cl_abap_typedescr=>kind_struct ).
  ENDMETHOD.

  METHOD xsequence_type_kind.
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_typedescr=>typekind_xsequence
      exp = '!' ).
  ENDMETHOD.

  METHOD local_class_of_class_pool.
    DATA lo_by_name TYPE REF TO cl_abap_typedescr.
    DATA lo_by_ref  TYPE REF TO cl_abap_typedescr.
    DATA lo_object  TYPE REF TO lcl_test.

    lo_by_name = cl_abap_typedescr=>describe_by_name( '\CLASS-POOL=CL_ABAP_TYPEDESCR\CLASS=LCL_TEST' ).
    CREATE OBJECT lo_object.
    lo_by_ref = cl_abap_typedescr=>describe_by_object_ref( lo_object ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_by_name->kind
      exp = cl_abap_typedescr=>kind_class ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_by_name->get_relative_name( )
      exp = 'LCL_TEST' ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_by_name->absolute_name
      exp = lo_by_ref->absolute_name ).
  ENDMETHOD.

  METHOD global_class.
    DATA lo_type TYPE REF TO cl_abap_typedescr.

    lo_type = cl_abap_typedescr=>describe_by_name( '\CLASS=CL_ABAP_STRUCTDESCR' ).

    cl_abap_unit_assert=>assert_equals(
      act = lo_type->kind
      exp = cl_abap_typedescr=>kind_class ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->get_relative_name( )
      exp = 'CL_ABAP_STRUCTDESCR' ).
  ENDMETHOD.

ENDCLASS.


CLASS ltcl_ddic_header DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PRIVATE SECTION.
    METHODS transparent_table FOR TESTING RAISING cx_static_check.
    METHODS structure FOR TESTING RAISING cx_static_check.
    METHODS data_element FOR TESTING RAISING cx_static_check.
    METHODS no_ddic_type FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_ddic_header IMPLEMENTATION.

  METHOD transparent_table.
    DATA ls_header TYPE x030l.
    ls_header = cl_abap_typedescr=>describe_by_name( 'T100' )->get_ddic_header( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_header-tabname
      exp = 'T100' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_header-tabtype
      exp = 'T' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_header-tabform
      exp = 'T' ).
  ENDMETHOD.

  METHOD structure.
    DATA ls_header TYPE x030l.
    ls_header = cl_abap_typedescr=>describe_by_name( 'SYMSG' )->get_ddic_header( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_header-tabname
      exp = 'SYMSG' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_header-tabtype
      exp = 'J' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_header-tabform
      exp = 'J' ).
  ENDMETHOD.

  METHOD data_element.
    DATA ls_header TYPE x030l.
    ls_header = cl_abap_typedescr=>describe_by_name( 'PROGNAME' )->get_ddic_header( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_header-tabname
      exp = 'PROGNAME' ).
  ENDMETHOD.

  METHOD no_ddic_type.
    TYPES: BEGIN OF ty_local,
             field TYPE i,
           END OF ty_local.
    DATA ls_local  TYPE ty_local.
    DATA lo_descr  TYPE REF TO cl_abap_typedescr.
    lo_descr = cl_abap_typedescr=>describe_by_data( ls_local ).
    lo_descr->get_ddic_header(
      EXCEPTIONS
        not_found    = 1
        no_ddic_type = 2
        OTHERS       = 3 ).
    cl_abap_unit_assert=>assert_equals(
      act = sy-subrc
      exp = 2 ).
  ENDMETHOD.

ENDCLASS.
