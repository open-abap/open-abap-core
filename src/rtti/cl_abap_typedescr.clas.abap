CLASS cl_abap_typedescr DEFINITION PUBLIC.
* todo, this class should be ABSTRACT
  PUBLIC SECTION.
    CLASS-METHODS
      describe_by_data
        IMPORTING p_data             TYPE any
        RETURNING VALUE(p_descr_ref) TYPE REF TO cl_abap_typedescr.

    CLASS-METHODS
      describe_by_name
        IMPORTING
          p_name             TYPE clike
        RETURNING
          VALUE(p_descr_ref) TYPE REF TO cl_abap_typedescr
        EXCEPTIONS
          type_not_found.

    CLASS-METHODS
      describe_by_data_ref
        IMPORTING
          p_data_ref         TYPE REF TO data
        RETURNING
          VALUE(p_descr_ref) TYPE REF TO cl_abap_typedescr
        EXCEPTIONS
          reference_is_initial.

    CLASS-METHODS
      describe_by_object_ref
        IMPORTING
          p_object_ref       TYPE REF TO object
        RETURNING
          VALUE(p_descr_ref) TYPE REF TO cl_abap_typedescr
        EXCEPTIONS
          reference_is_initial.

    METHODS get_ddic_header
      RETURNING
        VALUE(p_header) TYPE x030l
      EXCEPTIONS
        not_found
        no_ddic_type.

    METHODS
      get_relative_name
        RETURNING
          VALUE(p_relative_name) TYPE string.

    METHODS
      is_ddic_type
        RETURNING
          VALUE(p_abap_bool) TYPE abap_bool.

    METHODS is_instantiatable
      RETURNING
        VALUE(p_result) TYPE abap_bool.

    METHODS get_ddic_object
      RETURNING
        VALUE(p_object) TYPE dd_x031l_table
      EXCEPTIONS
        not_found
        no_ddic_type.

    DATA type_kind     TYPE abap_typekind.
    DATA kind          TYPE c LENGTH 1.
    DATA ddic          TYPE abap_bool.
    DATA length        TYPE i.
    DATA decimals      TYPE i.
    DATA absolute_name TYPE abap_abstypename.
    DATA relative_name TYPE string.

    "! these are internal open-abap types, may change anytime
    DATA internal_qualified_name TYPE string.
    DATA internal_ddic_name TYPE string.
    "! short text of a DDIC table field typed with a built-in type
    DATA internal_description TYPE string.

    CONSTANTS typekind_any TYPE abap_typekind VALUE '~'.
    CONSTANTS typekind_char TYPE abap_typekind VALUE 'C'.
    CONSTANTS typekind_class TYPE abap_typekind VALUE '*'.
    CONSTANTS typekind_clike TYPE abap_typekind VALUE '&'.
    CONSTANTS typekind_csequence TYPE abap_typekind VALUE '?'.
    CONSTANTS typekind_data TYPE abap_typekind VALUE '#'.
    CONSTANTS typekind_date TYPE abap_typekind VALUE 'D'.
    CONSTANTS typekind_decfloat TYPE abap_typekind VALUE '/'.
    CONSTANTS typekind_decfloat16 TYPE abap_typekind VALUE 'a'.
    CONSTANTS typekind_decfloat34 TYPE abap_typekind VALUE 'e'.
    CONSTANTS typekind_dref TYPE abap_typekind VALUE 'l'.
    CONSTANTS typekind_enum TYPE abap_typekind VALUE 'k'.
    CONSTANTS typekind_float TYPE abap_typekind VALUE 'F'.
    CONSTANTS typekind_hex TYPE abap_typekind VALUE 'X'.
    CONSTANTS typekind_int TYPE abap_typekind VALUE 'I'.
    CONSTANTS typekind_int1 TYPE abap_typekind VALUE 'b'.
    CONSTANTS typekind_int2 TYPE abap_typekind VALUE 's'.
    CONSTANTS typekind_int8 TYPE abap_typekind VALUE '8'.
    CONSTANTS typekind_intf TYPE abap_typekind VALUE '+'.
    CONSTANTS typekind_iref TYPE abap_typekind VALUE 'm'.
    CONSTANTS typekind_num TYPE abap_typekind VALUE 'N'.
    CONSTANTS typekind_numeric TYPE abap_typekind VALUE '%'.
    CONSTANTS typekind_oref TYPE abap_typekind VALUE 'r'.
    CONSTANTS typekind_packed TYPE abap_typekind VALUE 'P'.
    CONSTANTS typekind_simple TYPE abap_typekind VALUE '$'.
    CONSTANTS typekind_string TYPE abap_typekind VALUE 'g'.
    CONSTANTS typekind_struct1 TYPE abap_typekind VALUE 'u'.
    CONSTANTS typekind_struct2 TYPE abap_typekind VALUE 'v'.
    CONSTANTS typekind_table TYPE abap_typekind VALUE 'h'.
    CONSTANTS typekind_time TYPE abap_typekind VALUE 'T'.
    CONSTANTS typekind_utclong TYPE abap_typekind VALUE 'p'.
    CONSTANTS typekind_w TYPE abap_typekind VALUE 'w'.
    CONSTANTS typekind_xstring TYPE abap_typekind VALUE 'y'.
    CONSTANTS typekind_xsequence TYPE abap_typekind VALUE '!'.

    CONSTANTS kind_elem   TYPE c LENGTH 1 VALUE 'E'.
    CONSTANTS kind_struct TYPE c LENGTH 1 VALUE 'S'.
    CONSTANTS kind_table  TYPE c LENGTH 1 VALUE 'T'.
    CONSTANTS kind_ref    TYPE c LENGTH 1 VALUE 'R'.
    CONSTANTS kind_class  TYPE c LENGTH 1 VALUE 'C'.
    CONSTANTS kind_intf   TYPE c LENGTH 1 VALUE 'I'.

    CONSTANTS true  TYPE abap_bool VALUE abap_true.
    CONSTANTS false TYPE abap_bool VALUE abap_false.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_cache,
             type_id TYPE string,
             descr   TYPE REF TO cl_abap_typedescr,
           END OF ty_cache.

    CLASS-DATA gt_cache TYPE HASHED TABLE OF ty_cache
      WITH UNIQUE KEY type_id.
    CLASS-DATA gv_counter TYPE n LENGTH 10.

    CLASS-METHODS describe_by_dashes
      IMPORTING p_name      TYPE clike
      RETURNING VALUE(type) TYPE REF TO cl_abap_typedescr.

    CLASS-METHODS is_deep
      IMPORTING  io_struct     TYPE REF TO cl_abap_structdescr
      RETURNING VALUE(rv_deep) TYPE abap_bool.

    CLASS-METHODS get_type_id
      IMPORTING p_data         TYPE any
      RETURNING VALUE(type_id) TYPE string.
ENDCLASS.

CLASS cl_abap_typedescr IMPLEMENTATION.

  METHOD get_ddic_object.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD is_instantiatable.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD describe_by_dashes.
    DATA lt_parts   TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lv_part    LIKE LINE OF lt_parts.
    DATA lo_current TYPE REF TO cl_abap_typedescr.
    DATA lo_struct  TYPE REF TO cl_abap_structdescr.

    SPLIT p_name AT '-' INTO TABLE lt_parts.

    LOOP AT lt_parts INTO lv_part.
      IF lo_current IS INITIAL.
        lo_current = describe_by_name( lv_part ).
      ELSEIF lo_current->kind = kind_struct.
        lo_struct ?= lo_current.
        lo_current = lo_struct->get_component_type( lv_part ).
      ENDIF.
    ENDLOOP.

    type = lo_current.
  ENDMETHOD.

  METHOD describe_by_name.
    DATA ref         TYPE REF TO data.
    DATA objectdescr TYPE REF TO cl_abap_objectdescr.
    DATA oo_type     TYPE string.
    DATA lv_any      TYPE string.
    DATA lv_absolute TYPE string.
    DATA lv_offset   TYPE i.

* an ABSOLUTE type name - the spelling a serialized type descriptor carries -
* is resolved by its relative part, as a system does: \TYPE=STRING is STRING.
* FIND rather than a prefix strip, so that \TYPE-POOL=ABAP\TYPE=ABAP_BOOL
* finds the segment that names the type; generated names (%) are left alone,
* their relative part names nothing
    lv_absolute = p_name.
    IF lv_absolute CP '\TYPE*' AND lv_absolute NA '%'.
      FIND FIRST OCCURRENCE OF '\TYPE=' IN lv_absolute MATCH OFFSET lv_offset.
      IF sy-subrc = 0.
        lv_offset = lv_offset + 6.
        lv_absolute = lv_absolute+lv_offset.
        p_descr_ref = describe_by_name( lv_absolute ).
        RETURN.
      ENDIF.
    ENDIF.

* a type declared in a class or interface, \CLASS=ZCL_X\TYPE=TY_Y, is ZCL_X=>TY_Y
    IF ( lv_absolute CP '\CLASS=*\TYPE=*' OR lv_absolute CP '\INTERFACE=*\TYPE=*' ) AND lv_absolute NA '%'.
      REPLACE FIRST OCCURRENCE OF REGEX '^\\(CLASS|INTERFACE)=' IN lv_absolute WITH ''.
      REPLACE FIRST OCCURRENCE OF '\TYPE=' IN lv_absolute WITH '=>'.
      p_descr_ref = describe_by_name( lv_absolute ).
      RETURN.
    ENDIF.

* a local class of a class pool, \CLASS-POOL=ZCL_X\CLASS=LCL_Y, by the internal name the runtime registers it
* under, a global class or interface, \CLASS=ZCL_X, by its name
    IF lv_absolute CP '\CLASS-POOL=*\CLASS=*' AND lv_absolute NS '\TYPE=' AND lv_absolute NA '%'.
      p_descr_ref = describe_by_name( kernel_internal_name=>rtti_to_internal( lv_absolute ) ).
      RETURN.
    ELSEIF ( lv_absolute CP '\CLASS=*' OR lv_absolute CP '\INTERFACE=*' ) AND lv_absolute NS '\TYPE=' AND lv_absolute NA '%'.
      REPLACE FIRST OCCURRENCE OF REGEX '^\\(CLASS|INTERFACE)=' IN lv_absolute WITH ''.
      p_descr_ref = describe_by_name( lv_absolute ).
      RETURN.
    ENDIF.

* note, p_name might be internal name, so check and skip these,
    IF p_name CA '-' AND p_name NP 'CLAS-*' AND p_name NP 'PROG-*'.
      p_descr_ref = describe_by_dashes( p_name ).
      RETURN.
    ENDIF.

    WRITE '@KERNEL oo_type.set(abap.Classes[p_name.get().toUpperCase().trimEnd()]?.INTERNAL_TYPE || "");'.
    WRITE '@KERNEL lv_any = abap.Classes[p_name.get().toUpperCase().trimEnd()];'.

    CASE oo_type.
      WHEN 'INTF'.
        p_descr_ref = cl_abap_intfdescr=>_construct( lv_any ).
        p_descr_ref->type_kind = typekind_intf.
        p_descr_ref->kind = kind_intf.
        p_descr_ref->relative_name = to_upper( p_name ).
        p_descr_ref->absolute_name = '\CLASS=' && to_upper( p_name ).
        objectdescr ?= p_descr_ref.
        objectdescr->mv_object_name = to_upper( p_name ).
        objectdescr->mv_object_type = oo_type.
      WHEN 'CLAS'.
*        WRITE '@KERNEL console.dir(p_name);'.
        p_descr_ref = cl_abap_classdescr=>_construct( lv_any ).
        p_descr_ref->type_kind = typekind_class.
        p_descr_ref->kind = kind_class.
        p_descr_ref->relative_name = to_upper( p_name ).
        IF p_name CP 'CLAS-*'.
* the relative name of a local class is its own name, as describe_by_object_ref( ) gives it
          FIND REGEX '-([^-]+)$' IN p_name SUBMATCHES p_descr_ref->relative_name.
          p_descr_ref->relative_name = to_upper( p_descr_ref->relative_name ).
          p_descr_ref->absolute_name = kernel_internal_name=>internal_to_rtti( p_name ).
        ELSE.
          p_descr_ref->absolute_name = '\CLASS=' && to_upper( p_name ).
        ENDIF.
        objectdescr ?= p_descr_ref.
        objectdescr->mv_object_name = to_upper( p_name ).
        objectdescr->mv_object_type = oo_type.
      WHEN OTHERS.
        TRY.
            CREATE DATA ref TYPE (p_name).
          CATCH cx_sy_create_data_error.
            RAISE type_not_found.
        ENDTRY.
        p_descr_ref = describe_by_data_ref( ref ).
    ENDCASE.
  ENDMETHOD.

  METHOD get_relative_name.
    p_relative_name = relative_name.
  ENDMETHOD.

  METHOD get_ddic_header.
* only what the DDIC object definition gives is filled, not the runtime values of the nametab:
* time stamps, byte lengths, counts and flags
    DATA lv_object_type TYPE string.
    DATA lv_category    TYPE string.

    IF ddic = abap_false.
      RAISE no_ddic_type.
    ENDIF.

    WRITE '@KERNEL lv_object_type.set(abap.DDIC[this.relative_name.get()]?.objectType || "");'.
    WRITE '@KERNEL lv_category.set(abap.DDIC[this.relative_name.get()]?.tableCategory || "");'.
    IF lv_object_type IS INITIAL.
      RAISE not_found.
    ENDIF.

    p_header-tabname = relative_name.

* TABTYPE is the kind of the object, TABFORM how it is stored in the database
    CASE lv_category.
      WHEN 'TRANSP'.
        p_header-tabtype = 'T'.
        p_header-tabform = 'T'.
      WHEN 'POOL'.
        p_header-tabtype = 'T'.
        p_header-tabform = 'P'.
      WHEN 'CLUSTER'.
        p_header-tabtype = 'T'.
        p_header-tabform = 'C'.
      WHEN 'INTTAB'.
        p_header-tabtype = 'J'.
        p_header-tabform = 'J'.
    ENDCASE.
  ENDMETHOD.

  METHOD is_ddic_type.
    p_abap_bool = ddic.
  ENDMETHOD.

  METHOD describe_by_data_ref.
    FIELD-SYMBOLS <ref> TYPE any.

    IF p_data_ref IS INITIAL.
      RAISE reference_is_initial.
    ENDIF.

    ASSIGN p_data_ref->* TO <ref>.
    p_descr_ref = describe_by_data( <ref> ).
  ENDMETHOD.

  METHOD describe_by_object_ref.
    DATA lv_name   TYPE string.
    DATA lo_cdescr TYPE REF TO cl_abap_classdescr.
    DATA lv_any    TYPE string.

    IF p_object_ref IS INITIAL.
      RAISE reference_is_initial.
    ENDIF.

    WRITE '@KERNEL lv_any = p_object_ref.get().constructor;'.

    lo_cdescr ?= cl_abap_classdescr=>_construct( lv_any ).
    lo_cdescr->type_kind = typekind_class.
    lo_cdescr->kind = kind_class.

    WRITE '@KERNEL lv_name.set(p_object_ref.get().constructor.name.toUpperCase());'.

    lo_cdescr->relative_name = lv_name.
    WRITE '@KERNEL lv_name.set(p_object_ref.get().constructor.INTERNAL_NAME);'.
    lo_cdescr->absolute_name = kernel_internal_name=>internal_to_rtti( lv_name ).

    p_descr_ref = lo_cdescr.
  ENDMETHOD.

  METHOD is_deep.

    DATA lt_components TYPE cl_abap_structdescr=>component_table.
    FIELD-SYMBOLS <ls_component> LIKE LINE OF lt_components.

    lt_components = io_struct->get_components( ).
    rv_deep = abap_false.

    LOOP AT lt_components ASSIGNING <ls_component>.
      IF <ls_component>-type->kind = kind_struct
          OR <ls_component>-type->type_kind = typekind_string
          OR <ls_component>-type->type_kind = typekind_xstring
          OR <ls_component>-type->kind = kind_table.
        rv_deep = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_type_id.
    WRITE '@KERNEL cl_abap_typedescr.runtimeTypeId ??= (data, seen = new WeakSet()) => {'.
    WRITE '@KERNEL   if (data?.constructor === undefined) { return String(data); }'.
    WRITE '@KERNEL   if (data.constructor.name === "FieldSymbol") { return cl_abap_typedescr.runtimeTypeId(data.getPointer(), seen); }'.
    WRITE '@KERNEL   const unwrap = value => value?.get?.() ?? value ?? "";'.
    WRITE '@KERNEL   const qualified = unwrap(data.getQualifiedName?.() || data.qualifiedName);'.
    WRITE '@KERNEL   const ddic = unwrap(data.getDDICName?.() || data.ddicName);'.
    WRITE '@KERNEL   let key = data.constructor.name + "|" + qualified + "|" + ddic;'.
    WRITE '@KERNEL   if (seen.has(data)) { return key + "|recursive"; }'.
    WRITE '@KERNEL   seen.add(data);'.
    WRITE '@KERNEL   if (data.constructor.name === "Structure") {'.
    WRITE '@KERNEL     key += "|" + Object.entries(data.get()).map(([name, value]) => name + ":" + cl_abap_typedescr.runtimeTypeId(value, seen)).join(",");'.
    WRITE '@KERNEL   } else if (data.constructor.name === "Table" || data.constructor.name === "HashedTable") {'.
    WRITE '@KERNEL     key += "|" + cl_abap_typedescr.runtimeTypeId(data.getRowType(), seen) + "|" + JSON.stringify(data.getOptions());'.
    WRITE '@KERNEL   } else if (data.constructor.name === "DataReference") {'.
    WRITE '@KERNEL     key += "|" + cl_abap_typedescr.runtimeTypeId(data.type, seen);'.
    WRITE '@KERNEL   } else {'.
    WRITE '@KERNEL     key += "|" + unwrap(data.getLength?.()) + "|" + unwrap(data.getDecimals?.()) + "|" + unwrap(data.getConversionExit?.()) + "|" + unwrap(data.RTTIName) + "|" + unwrap(data.getDescription?.());'.
    WRITE '@KERNEL   }'.
    WRITE '@KERNEL   return key;'.
    WRITE '@KERNEL };'.
    WRITE '@KERNEL type_id.set(cl_abap_typedescr.runtimeTypeId(p_data));'.
  ENDMETHOD.

  METHOD describe_by_data.

    DATA lo_elem      TYPE REF TO cl_abap_elemdescr.
    DATA lo_struct    TYPE REF TO cl_abap_structdescr.
    DATA lo_referenced TYPE REF TO cl_abap_typedescr.
    DATA lv_any       TYPE string.
    DATA lv_convexit  TYPE string.
    DATA lv_ddicname  TYPE string.
    DATA lv_description TYPE string.
    DATA lv_decimals  TYPE i.
    DATA lv_generic   TYPE abap_bool.
    DATA lv_length    TYPE i.
    DATA lv_name      TYPE string.
    DATA lv_prefix    TYPE string.
    DATA lv_qualified TYPE string.
    DATA lv_rtti_name TYPE string.
    DATA lv_type_id   TYPE string.
    DATA ls_cache     TYPE ty_cache.

    lv_type_id = get_type_id( p_data ).
    READ TABLE gt_cache INTO ls_cache WITH TABLE KEY type_id = lv_type_id.
    IF sy-subrc = 0.
      p_descr_ref = ls_cache-descr.
      RETURN.
    ENDIF.

    WRITE '@KERNEL lv_name.set(p_data.constructor.name);'.
    WRITE '@KERNEL lv_length.set(p_data.getLength ? p_data.getLength() : 0);'.
    WRITE '@KERNEL lv_decimals.set(p_data.getDecimals ? p_data.getDecimals() : 0);'.
    WRITE '@KERNEL lv_generic.set(p_data.constructor.name === "DataReference" && p_data.getPointer() === undefined && p_data.type?.constructor?.name === "Character" && p_data.type?.length === 4 && p_data.type?.extra === undefined ? "X" : " ");'.
* a reference created by CREATE DATA ... TYPE REF TO data carries no static type in the
* runtime: a REF TO data, whatever it points to - the target is not part of its type
    WRITE '@KERNEL if (p_data.constructor.name === "DataReference" && p_data.type === undefined) { lv_generic.set("X"); }'.

* These are the constructor names from the js runtime
    CASE lv_name.
      WHEN 'Integer'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_int.
        p_descr_ref->kind = kind_elem.
        p_descr_ref->length = 4.
        lo_elem ?= p_descr_ref.
        lo_elem->output_length = 11.
        p_descr_ref->absolute_name = 'I'.
      WHEN 'Integer8'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_int8.
        p_descr_ref->kind = kind_elem.
        p_descr_ref->length = 8.
        lo_elem ?= p_descr_ref.
        lo_elem->output_length = 20.
        p_descr_ref->absolute_name = 'INT8'.
      WHEN 'Numc'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_num.
        p_descr_ref->kind = kind_elem.
        p_descr_ref->length = lv_length * 2.
        lo_elem ?= p_descr_ref.
        lo_elem->output_length = lv_length.
      WHEN 'Hex' OR 'HexUInt8'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_hex.
        p_descr_ref->kind = kind_elem.
        p_descr_ref->length = lv_length.
        lo_elem ?= p_descr_ref.
        lo_elem->output_length = lv_length * 2.
      WHEN 'Date'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_date.
        p_descr_ref->kind = kind_elem.
        p_descr_ref->length = 16.
        lo_elem ?= p_descr_ref.
        lo_elem->output_length = 8.
        p_descr_ref->absolute_name = 'D'.
      WHEN 'Packed'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_packed.
        p_descr_ref->kind = kind_elem.
        p_descr_ref->length = lv_length.
        p_descr_ref->decimals = lv_decimals.
        lo_elem ?= p_descr_ref.
        lo_elem->output_length = lv_length * 2.
        IF lv_decimals > 0.
          lo_elem->output_length = lo_elem->output_length + 1.
        ENDIF.
      WHEN 'Time'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_time.
        p_descr_ref->kind = kind_elem.
        p_descr_ref->length = 12.
        lo_elem ?= p_descr_ref.
        lo_elem->output_length = 6.
        p_descr_ref->absolute_name = 'T'.
      WHEN 'Float'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_float.
        p_descr_ref->kind = kind_elem.
        p_descr_ref->length = 8.
        lo_elem ?= p_descr_ref.
        lo_elem->output_length = 24.
        p_descr_ref->absolute_name = 'F'.
      WHEN 'DecFloat34'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_decfloat34.
        p_descr_ref->kind = kind_elem.
      WHEN 'Structure'.
        lo_struct = cl_abap_structdescr=>construct_from_data( p_data ).
        p_descr_ref ?= lo_struct.
        IF is_deep( lo_struct ) = abap_true.
          p_descr_ref->type_kind = typekind_struct2.
        ELSE.
          p_descr_ref->type_kind = typekind_struct1.
        ENDIF.
        p_descr_ref->kind = kind_struct.
      WHEN 'Table' OR 'HashedTable'.
        p_descr_ref ?= cl_abap_tabledescr=>construct_from_data( p_data ).
        p_descr_ref->type_kind = typekind_table.
        p_descr_ref->kind = kind_table.
        p_descr_ref->length = 8. " yea, well, because it is. Pointer size?
      WHEN 'XString'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_xstring.
        p_descr_ref->kind = kind_elem.
        p_descr_ref->length = 8.
        p_descr_ref->absolute_name = 'XSTRING'.
      WHEN 'String'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_string.
        p_descr_ref->kind = kind_elem.
        p_descr_ref->length = 8.
        p_descr_ref->absolute_name = 'STRING'.
      WHEN 'Character'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_char.
        p_descr_ref->kind = kind_elem.
        p_descr_ref->length = lv_length * 2.
        lo_elem ?= p_descr_ref.
        lo_elem->output_length = lv_length.
      WHEN 'FieldSymbol'.
        WRITE '@KERNEL lv_name = p_data.getPointer();'.
        p_descr_ref = describe_by_data( lv_name ).
        RETURN.
      WHEN 'ABAPObject'.
        IF p_data IS INITIAL.
* note: using the name doesnt work for local classes
          WRITE '@KERNEL lv_rtti_name.set(p_data.RTTIName || "");'.
          WRITE '@KERNEL lv_name.set(p_data.qualifiedName || "");'.
          IF lv_rtti_name CP '\CLASS-POOL=*'.
* convert to internal name,
            lv_rtti_name = kernel_internal_name=>rtti_to_internal( lv_rtti_name ).
            lo_referenced = describe_by_name( lv_rtti_name ).
          ELSEIF lv_name IS NOT INITIAL.
            lo_referenced = describe_by_name( lv_name ).
          ELSE.
* its a generic object reference
            CREATE OBJECT lo_referenced TYPE cl_abap_objectdescr.
            lo_referenced->type_kind = typekind_class.
            lo_referenced->kind = kind_class.
            lo_referenced->absolute_name = '\CLASS=OBJECT'.
          ENDIF.
        ELSE.
          lo_referenced = describe_by_object_ref( p_data ).
        ENDIF.

        p_descr_ref = cl_abap_refdescr=>create( lo_referenced ).
        p_descr_ref->type_kind = typekind_oref.
        p_descr_ref->kind = kind_ref.
      WHEN 'UTCLong'.
        CREATE OBJECT p_descr_ref TYPE cl_abap_elemdescr.
        p_descr_ref->type_kind = typekind_utclong.
        p_descr_ref->kind = kind_elem.
      WHEN 'DataReference'.
        IF lv_generic = abap_true.
          " the generic type data is described as an elementary type
          CREATE OBJECT lo_referenced TYPE cl_abap_elemdescr.
          lo_referenced->type_kind = typekind_data.
          lo_referenced->kind = kind_elem.
          lo_referenced->absolute_name = '\TYPE=DATA'.
        ELSE.
          WRITE '@KERNEL lv_any = p_data.type;'.
          lo_referenced = describe_by_data( lv_any ).
        ENDIF.
        p_descr_ref = cl_abap_refdescr=>create( lo_referenced ).
        p_descr_ref->type_kind = typekind_dref.
        p_descr_ref->kind = kind_ref.
      WHEN OTHERS.
        WRITE / lv_name.
        ASSERT 1 = 'todo_cl_abap_typedescr'.
    ENDCASE.

*    WRITE '@KERNEL console.dir(p_data);'.

    WRITE '@KERNEL lv_ddicname.set(p_data.getDDICName ? p_data.getDDICName() || "" : "");'.
    WRITE '@KERNEL lv_convexit.set(p_data.getConversionExit ? p_data.getConversionExit() || "" : "");'.
    WRITE '@KERNEL lv_qualified.set(p_data.getQualifiedName ? p_data.getQualifiedName() || "" : "");'.
    WRITE '@KERNEL lv_description.set(p_data.getDescription ? p_data.getDescription() || "" : "");'.

    p_descr_ref->internal_qualified_name = lv_qualified.
    p_descr_ref->internal_ddic_name = lv_ddicname.
    p_descr_ref->internal_description = lv_description.

    IF lv_qualified NA '-'.
      p_descr_ref->absolute_name = lv_qualified.
    ELSEIF lv_ddicname <> ''.
      p_descr_ref->absolute_name = lv_ddicname.
    ENDIF.

* this is not completely correct, local type names and ddic names might overlap, but will work for now,
* todo: use/check getDDICName() in the future,
    WRITE '@KERNEL if(abap.DDIC[p_descr_ref.get().absolute_name.get().toUpperCase().trimEnd()]) { p_descr_ref.get().ddic.set("X"); }'.

    TRANSLATE p_descr_ref->absolute_name TO UPPER CASE.
    TRANSLATE p_descr_ref->relative_name TO UPPER CASE.

    IF p_descr_ref->absolute_name = 'ABAP_BOOL'.
      p_descr_ref->relative_name = 'ABAP_BOOL'.
      p_descr_ref->absolute_name = '\TYPE-POOL=ABAP\TYPE=ABAP_BOOL'.
    ELSEIF p_descr_ref->absolute_name IS INITIAL.
      gv_counter = gv_counter + 1.
      p_descr_ref->absolute_name = '\TYPE=%_T000000000000000' && gv_counter.
    ELSEIF p_descr_ref->absolute_name CS '=>'.
      SPLIT p_descr_ref->absolute_name AT '=>' INTO lv_prefix p_descr_ref->absolute_name.
      p_descr_ref->relative_name = p_descr_ref->absolute_name.
      p_descr_ref->absolute_name = '\CLASS=' && lv_prefix && '\TYPE=' && p_descr_ref->absolute_name.
    ELSEIF p_descr_ref->type_kind = typekind_oref.
      p_descr_ref->relative_name = p_descr_ref->absolute_name.
      p_descr_ref->absolute_name = '\CLASS=' && p_descr_ref->absolute_name.
    ELSE.
      p_descr_ref->relative_name = p_descr_ref->absolute_name.
      p_descr_ref->absolute_name = '\TYPE=' && p_descr_ref->absolute_name.
    ENDIF.

    IF lv_convexit <> ''.
      lo_elem->edit_mask = '==' && lv_convexit.
    ENDIF.

    INSERT VALUE #(
      type_id = lv_type_id
      descr   = p_descr_ref ) INTO TABLE gt_cache.

  ENDMETHOD.

ENDCLASS.
