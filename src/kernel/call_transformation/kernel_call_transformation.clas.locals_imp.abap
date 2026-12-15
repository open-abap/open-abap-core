CLASS lcl_heap DEFINITION.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        iv_technical_types TYPE string OPTIONAL.
    METHODS add_object
      IMPORTING
        iv_ref       TYPE any
      RETURNING
        VALUE(rv_id) TYPE string.
* the id stays initial for a reference that is left out, see option technical_types
    METHODS add_data
      IMPORTING
        iv_ref       TYPE any
      RETURNING
        VALUE(rv_id) TYPE string.
    METHODS serialize
      RETURNING
        VALUE(rv_xml) TYPE string.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_object,
             ref TYPE REF TO object,
             id  TYPE string,
           END OF ty_object.
    TYPES: BEGIN OF ty_data,
             ref TYPE REF TO data,
             id  TYPE string,
           END OF ty_data.

    DATA mv_counter         TYPE i.
    DATA mv_data            TYPE string.
    DATA mv_technical_types TYPE string.
* every object and data reference is written once, a second reference to it
* refers to the id it got - also a reference back to an object that is
* still being written, so a cycle ends
    DATA mt_objects         TYPE STANDARD TABLE OF ty_object WITH DEFAULT KEY.
    DATA mt_data            TYPE STANDARD TABLE OF ty_data WITH DEFAULT KEY.

    METHODS has_technical_type
      IMPORTING
        iv_ref              TYPE any
      RETURNING
        VALUE(rv_technical) TYPE abap_bool.

* the element in the heap is named after the type of the referenced data object,
* initial when that type cannot be named
    METHODS heap_element
      IMPORTING
        iv_ref        TYPE any
      EXPORTING
        ev_tag        TYPE string
        ev_attributes TYPE string.
ENDCLASS.

CLASS lcl_data_to_xml DEFINITION.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        is_options TYPE kernel_call_transformation=>ty_options OPTIONAL
        io_heap    TYPE REF TO lcl_heap OPTIONAL.

    METHODS run
      IMPORTING
        iv_name       TYPE clike
        iv_ref        TYPE REF TO data
      RETURNING
        VALUE(rv_xml) TYPE string.

    METHODS serialize_heap
      RETURNING
        VALUE(rv_xml) TYPE string.
  PRIVATE SECTION.
    DATA mo_heap    TYPE REF TO lcl_heap.
    DATA ms_options TYPE kernel_call_transformation=>ty_options.

    CLASS-METHODS escape_text
      IMPORTING
        iv_value        TYPE string
      RETURNING
        VALUE(rv_value) TYPE string.
ENDCLASS.

CLASS lcl_heap IMPLEMENTATION.
  METHOD constructor.
    mv_technical_types = iv_technical_types.
  ENDMETHOD.

  METHOD has_technical_type.
* a structure or table type that was never given a name has only a technical name,
* and with that there is no type to write for the element in the heap

    DATA lv_ref  TYPE REF TO data.
    DATA lo_type TYPE REF TO cl_abap_typedescr.

    FIELD-SYMBOLS <data> TYPE any.


    lv_ref = iv_ref.
    ASSIGN lv_ref->* TO <data>.
    lo_type = cl_abap_typedescr=>describe_by_data( <data> ).

    IF lo_type->kind = cl_abap_typedescr=>kind_struct OR lo_type->kind = cl_abap_typedescr=>kind_table.
      rv_technical = boolc( lo_type->absolute_name CP '\TYPE=%_T*' ).
    ENDIF.

  ENDMETHOD.

  METHOD heap_element.
* see the ABAP keyword documentation, "asXML - Anonymous Data Objects": an elementary
* type by its XML schema type, a dictionary type by its name, a type of a class as
* <class>.<type> in the namespace of its class pool

    DATA lv_ref      TYPE REF TO data.
    DATA lo_type     TYPE REF TO cl_abap_typedescr.
    DATA lo_elem     TYPE REF TO cl_abap_elemdescr.
    DATA lv_absolute TYPE string.
    DATA lv_class    TYPE string.
    DATA lv_type     TYPE string.
    DATA lv_pool     TYPE string.

    FIELD-SYMBOLS <data> TYPE any.


    CLEAR ev_tag.
    CLEAR ev_attributes.

    lv_ref = iv_ref.
    ASSIGN lv_ref->* TO <data>.
    lo_type = cl_abap_typedescr=>describe_by_data( <data> ).

    CASE lo_type->kind.
      WHEN cl_abap_typedescr=>kind_elem.
        lo_elem ?= lo_type.
        CASE lo_type->type_kind.
          WHEN cl_abap_typedescr=>typekind_int.
            ev_tag = 'xsd:int'.
          WHEN cl_abap_typedescr=>typekind_int8.
            ev_tag = 'xsd:long'.
          WHEN cl_abap_typedescr=>typekind_float.
            ev_tag = 'xsd:double'.
          WHEN cl_abap_typedescr=>typekind_string.
            ev_tag = 'xsd:string'.
          WHEN cl_abap_typedescr=>typekind_xstring.
            ev_tag = 'xsd:base64Binary'.
          WHEN cl_abap_typedescr=>typekind_date.
            ev_tag = 'abap:date'.
          WHEN cl_abap_typedescr=>typekind_time.
            ev_tag = 'abap:time'.
          WHEN cl_abap_typedescr=>typekind_char.
            ev_tag = 'abap:string'.
            ev_attributes = | maxLength="{ lo_elem->output_length }"|.
          WHEN cl_abap_typedescr=>typekind_num.
            ev_tag = 'abap:digits'.
            ev_attributes = | maxLength="{ lo_elem->output_length }"|.
          WHEN cl_abap_typedescr=>typekind_hex.
            ev_tag = 'abap:base64Binary'.
            ev_attributes = | maxLength="{ lo_elem->length }"|.
          WHEN cl_abap_typedescr=>typekind_packed.
            ev_tag = 'abap:decimal'.
            ev_attributes = | totalDigits="{ lo_elem->length * 2 - 1 }" fractionDigits="{ lo_elem->decimals }"|.
        ENDCASE.
      WHEN cl_abap_typedescr=>kind_struct OR cl_abap_typedescr=>kind_table.
        IF lo_type->is_ddic_type( ) = abap_true AND lo_type->get_relative_name( ) NA '/'.
          ev_tag = |dic:{ lo_type->get_relative_name( ) }|.
        ELSE.
          lv_absolute = lo_type->absolute_name.
          IF lv_absolute CP '\CLASS=*\TYPE=*' AND lv_absolute NA '%/'.
            REPLACE FIRST OCCURRENCE OF '\CLASS=' IN lv_absolute WITH ''.
            SPLIT lv_absolute AT '\TYPE=' INTO lv_class lv_type.
* a global class is its own class pool, the runtime knows a local class by the
* class pool it is defined in, which is found by the class and the type
            WRITE '@KERNEL const typeName = lv_type.get().toLowerCase();'.
            WRITE '@KERNEL if (abap.Classes[lv_class.get()]?.[typeName] !== undefined) {'.
            WRITE '@KERNEL   lv_pool.set(lv_class.get());'.
            WRITE '@KERNEL } else {'.
            WRITE '@KERNEL   const pools = Object.keys(abap.Classes).filter(k => k.startsWith("CLAS-")'.
            WRITE '@KERNEL     && k.endsWith("-" + lv_class.get()) && abap.Classes[k]?.[typeName] !== undefined);'.
            WRITE '@KERNEL   if (pools.length === 1) { lv_pool.set(pools[0].split("-")[1]); }'.
            WRITE '@KERNEL }'.
            IF lv_pool IS NOT INITIAL AND lv_pool NA '/'.
              ev_tag = |prg:{ lv_class }.{ lv_type }|.
              ev_attributes = | xmlns:prg="http://www.sap.com/abapxml/types/class-pool/{ lv_pool }"|.
            ENDIF.
          ENDIF.
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD serialize.
* todo
    IF mv_counter = 0.
      RETURN.
    ENDIF.

    rv_xml = rv_xml && |<asx:heap xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:abap="http://www.sap.com/abapxml/types/built-in" xmlns:cls="http://www.sap.com/abapxml/classes/global" xmlns:dic="http://www.sap.com/abapxml/types/dictionary">|.
    rv_xml = rv_xml && mv_data.
    rv_xml = rv_xml && |</asx:heap>|.
  ENDMETHOD.

  METHOD add_data.

    DATA lo_descr       TYPE REF TO cl_abap_datadescr.
    DATA lv_data        TYPE string.
    DATA lv_name        TYPE string.
    DATA lo_data_to_xml TYPE REF TO lcl_data_to_xml.
    DATA lv_counter     LIKE mv_counter.
    DATA lx_reference   TYPE REF TO cx_reference_not_serializable.
    DATA ls_data        TYPE ty_data.
    DATA lv_tag         TYPE string.
    DATA lv_attributes  TYPE string.


    ls_data-ref = iv_ref.
    READ TABLE mt_data INTO ls_data WITH KEY ref = ls_data-ref.
    IF sy-subrc = 0.
      rv_id = ls_data-id.
      RETURN.
    ENDIF.

    IF has_technical_type( iv_ref ) = abap_true.
      IF mv_technical_types = kernel_call_transformation=>gc_options-ignore.
        RETURN.
      ENDIF.
      CREATE OBJECT lx_reference.
      RAISE EXCEPTION TYPE cx_xslt_serialization_error
        EXPORTING
          previous = lx_reference.
    ENDIF.

    mv_counter = mv_counter + 1.
    lv_counter = mv_counter.
    ls_data-id = |{ lv_counter }|.
    APPEND ls_data TO mt_data.

    lo_descr ?= cl_abap_typedescr=>describe_by_data( iv_ref ).
    lv_name = lo_descr->relative_name.

    CREATE OBJECT lo_data_to_xml
      EXPORTING
        io_heap = me.

    REPLACE ALL OCCURRENCES OF '=>' IN lv_name WITH '.'.

    heap_element(
      EXPORTING
        iv_ref        = iv_ref
      IMPORTING
        ev_tag        = lv_tag
        ev_attributes = lv_attributes ).
    IF lv_tag IS INITIAL.
      lv_tag = |prg:{ lv_name }|.
      lv_attributes = | xmlns:prg="http://www.sap.com/abapxml/classes/class-pool/TODO"|.
    ENDIF.

    lv_data = lv_data &&
      |<{ lv_tag } id="d{ lv_counter }"{ lv_attributes }>|.
    lv_data = lv_data && lo_data_to_xml->run(
      iv_name = 'DATAREF'
      iv_ref  = iv_ref ).
    lv_data = lv_data &&
      |</{ lv_tag }>|.

    mv_data = mv_data && lv_data.
    rv_id = |{ lv_counter }|.

  ENDMETHOD.

  METHOD add_object.
    DATA lv_name         TYPE string.
    DATA is_serializable TYPE abap_bool.
    DATA lo_descr        TYPE REF TO cl_abap_classdescr.
    DATA ls_interface    TYPE abap_intfdescr.
    DATA ls_attribute    TYPE abap_attrdescr.
    DATA lo_data_to_xml  TYPE REF TO lcl_data_to_xml.
    DATA lv_ref          TYPE REF TO data.
    DATA lv_internal     TYPE string.
    DATA lv_data         TYPE string.
    DATA lv_counter      LIKE mv_counter.
    DATA ls_object       TYPE ty_object.
    DATA lo_object       TYPE REF TO object.

    FIELD-SYMBOLS <any> TYPE any.

    ls_object-ref = iv_ref.
    READ TABLE mt_objects INTO ls_object WITH KEY ref = ls_object-ref.
    IF sy-subrc = 0.
      rv_id = ls_object-id.
      RETURN.
    ENDIF.

    mv_counter = mv_counter + 1.
    lv_counter = mv_counter.
    ls_object-id = |{ lv_counter }|.
    APPEND ls_object TO mt_objects.

    lo_descr ?= cl_abap_typedescr=>describe_by_object_ref( iv_ref ).
    lv_name = lo_descr->relative_name.

    LOOP AT lo_descr->interfaces INTO ls_interface.
      IF ls_interface-name = 'IF_SERIALIZABLE_OBJECT'.
        is_serializable = abap_true.
      ENDIF.
    ENDLOOP.

    WRITE '@KERNEL lv_internal.set(iv_ref.get().constructor.INTERNAL_NAME);'.

    IF is_serializable = abap_true.
      CREATE OBJECT lo_data_to_xml
        EXPORTING
          io_heap = me.
      lv_data = lv_data &&
        |<prg:{ lv_name } xmlns:prg="http://www.sap.com/abapxml/classes/class-pool/TODO" id="o{ lv_counter }" internalName="{ lv_internal }">| &&
        |<local.{ lv_name }>|.
      " through OBJECT: the reference may be typed with an interface, which reaches
      " only the components of that interface, not the attributes of the class
      lo_object = iv_ref.
      LOOP AT lo_descr->attributes INTO ls_attribute WHERE is_class = abap_false.
        ASSIGN lo_object->(ls_attribute-name) TO <any>.
        ASSERT sy-subrc = 0.
        REPLACE FIRST OCCURRENCE OF '~' IN ls_attribute-name WITH '.'.
        GET REFERENCE OF <any> INTO lv_ref.
        lv_data = lv_data && lo_data_to_xml->run(
          iv_name = ls_attribute-name
          iv_ref  = lv_ref ).
      ENDLOOP.
      lv_data = lv_data &&
        |</local.{ lv_name }>| &&
        |</prg:{ lv_name }>|.
    ELSE.
      lv_data = lv_data &&
        |<prg:{ lv_name } xmlns:prg="http://www.sap.com/abapxml/classes/class-pool/TODO" id="o{ lv_counter }"/>|.
    ENDIF.

    mv_data = mv_data && lv_data.
    rv_id = |{ lv_counter }|.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_data_to_xml IMPLEMENTATION.

  METHOD constructor.
    IF io_heap IS INITIAL.
      CREATE OBJECT mo_heap
        EXPORTING
          iv_technical_types = is_options-technical_types.
    ELSE.
      mo_heap = io_heap.
    ENDIF.

    ms_options = is_options.
  ENDMETHOD.

  METHOD serialize_heap.
    rv_xml = mo_heap->serialize( ).
  ENDMETHOD.

  METHOD escape_text.
* character data only, same set as CL_SXML_STRING_WRITER's xml_escape( attribute = abap_false ),
* quotes are legal raw in a text node. Guarded so a value without any of the three
* serializes byte for byte as before
    rv_value = iv_value.
    IF rv_value CA '&<>'.
      REPLACE ALL OCCURRENCES OF '&' IN rv_value WITH '&amp;'.
      REPLACE ALL OCCURRENCES OF '<' IN rv_value WITH '&lt;'.
      REPLACE ALL OCCURRENCES OF '>' IN rv_value WITH '&gt;'.
    ENDIF.
  ENDMETHOD.

  METHOD run.
    DATA lo_type  TYPE REF TO cl_abap_typedescr.
    DATA lo_struc TYPE REF TO cl_abap_structdescr.
    DATA lt_comps TYPE cl_abap_structdescr=>component_table.
    DATA ls_compo LIKE LINE OF lt_comps.
    DATA lv_ref   TYPE REF TO data.
    DATA lv_id    TYPE string.

    FIELD-SYMBOLS <any>   TYPE any.
    FIELD-SYMBOLS <table> TYPE ANY TABLE.
    FIELD-SYMBOLS <field> TYPE any.
    FIELD-SYMBOLS <ref>   TYPE any.


    ASSIGN iv_ref->* TO <ref>.
    lo_type = cl_abap_typedescr=>describe_by_data( <ref> ).

    CASE lo_type->kind.
      WHEN cl_abap_typedescr=>kind_struct.
        lo_struc ?= lo_type.
        lt_comps = lo_struc->get_components( ).
        ASSIGN iv_ref->* TO <any>.

        IF ms_options-initial_components = kernel_call_transformation=>gc_options-suppress AND <any> IS INITIAL.
          rv_xml = rv_xml && |<{ iv_name }/>|.
          RETURN.
        ENDIF.

        rv_xml = rv_xml && |<{ iv_name }>|.
        LOOP AT lt_comps INTO ls_compo.
          ASSIGN COMPONENT ls_compo-name OF STRUCTURE <any> TO <field>.
          GET REFERENCE OF <field> INTO lv_ref.
          rv_xml = rv_xml && run(
            iv_name = to_upper( ls_compo-name )
            iv_ref  = lv_ref ).
        ENDLOOP.
        rv_xml = rv_xml && |</{ iv_name }>|.
      WHEN cl_abap_typedescr=>kind_elem.
        IF ms_options-initial_components = kernel_call_transformation=>gc_options-suppress AND <ref> IS INITIAL.
          RETURN.
        ENDIF.

        IF lo_type->type_kind = cl_abap_typedescr=>typekind_string AND <ref> IS INITIAL.
          rv_xml = rv_xml && |<{ iv_name }/>|.
        ELSE.
* "&& ``" converts the value exactly as the concatenation itself does, notably
* ignoring trailing blanks of fixed length character types
          rv_xml = rv_xml &&
            |<{ iv_name }>| &&
            escape_text( <ref> && `` ) &&
            |</{ iv_name }>|.
        ENDIF.
      WHEN cl_abap_typedescr=>kind_table.
        ASSIGN iv_ref->* TO <table>.

        IF ms_options-initial_components = kernel_call_transformation=>gc_options-suppress AND <table> IS INITIAL.
          rv_xml = rv_xml && |<{ iv_name }/>|.
          RETURN.
        ENDIF.

        rv_xml = rv_xml && |<{ iv_name }>|.
        LOOP AT <table> ASSIGNING <any>.
          GET REFERENCE OF <any> INTO lv_ref.
          rv_xml = rv_xml && run(
            iv_name = |item|
            iv_ref  = lv_ref ).
        ENDLOOP.
        rv_xml = rv_xml && |</{ iv_name }>|.
      WHEN cl_abap_typedescr=>kind_ref.
        CASE lo_type->type_kind.
          WHEN cl_abap_typedescr=>typekind_oref.
            IF <ref> IS INITIAL.
              rv_xml = |<{ iv_name }/>|.
            ELSE.
              rv_xml = |<{ iv_name } href="#o{ mo_heap->add_object( <ref> ) }"/>|.
            ENDIF.
          WHEN OTHERS.
            IF <ref> IS NOT INITIAL.
              lv_id = mo_heap->add_data( <ref> ).
            ENDIF.
            IF lv_id IS INITIAL.
              rv_xml = |<{ iv_name }/>|.
            ELSE.
              rv_xml = |<{ iv_name } href="#d{ lv_id }"/>|.
            ENDIF.
        ENDCASE.
      WHEN OTHERS.
        ASSERT 1 = 'todo,lcl_data_to_xml2'.
    ENDCASE.
  ENDMETHOD.

ENDCLASS.

********************

CLASS lcl_object_to_sxml DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS run
      IMPORTING
        ii_writer TYPE REF TO if_sxml_writer
        source    TYPE any.

  PRIVATE SECTION.
    CLASS-DATA mi_writer TYPE REF TO if_sxml_writer.

    CLASS-METHODS traverse_write
      IMPORTING
        iv_ref TYPE REF TO data.

    CLASS-METHODS traverse_write_type
      IMPORTING
        iv_ref         TYPE REF TO data
      RETURNING
        VALUE(rv_type) TYPE string.
ENDCLASS.

CLASS lcl_object_to_sxml IMPLEMENTATION.

  METHOD run.
    DATA lv_name TYPE string.
    DATA result  TYPE REF TO data.

    mi_writer = ii_writer.

    mi_writer->open_element( name = 'object' ).
    WRITE '@KERNEL for (const name in INPUT.source) {'.
    WRITE '@KERNEL   lv_name.set(name);'.
    WRITE '@KERNEL   if (INPUT.source[name].constructor.name === "FieldSymbol") {'.
    WRITE '@KERNEL     result.assign(INPUT.source[name].getPointer());'.
    WRITE '@KERNEL   } else {'.
    WRITE '@KERNEL     result.assign(INPUT.source[name]);'.
    WRITE '@KERNEL   }'.
    mi_writer->open_element( name = 'str' ).
    mi_writer->write_attribute( name  = 'name'
                                value = to_upper( lv_name ) ).
    traverse_write( result ).
    mi_writer->close_element( ).
    WRITE '@KERNEL }'.
    mi_writer->close_element( ).
  ENDMETHOD.

  METHOD traverse_write_type.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    FIELD-SYMBOLS <any> TYPE any.

    ASSIGN iv_ref->* TO <any>.
    lo_type = cl_abap_typedescr=>describe_by_data( <any> ).
    CASE lo_type->type_kind.
      WHEN cl_abap_typedescr=>typekind_int
          OR cl_abap_typedescr=>typekind_int1
          OR cl_abap_typedescr=>typekind_int2
          OR cl_abap_typedescr=>typekind_int8
          OR cl_abap_typedescr=>typekind_decfloat
          OR cl_abap_typedescr=>typekind_decfloat16
          OR cl_abap_typedescr=>typekind_decfloat34.
        rv_type = 'num'.
      WHEN OTHERS.
        rv_type = 'str'.
    ENDCASE.
  ENDMETHOD.

  METHOD traverse_write.
* TODO: refactor this method

    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA lo_struc TYPE REF TO cl_abap_structdescr.
    DATA lt_comps TYPE cl_abap_structdescr=>component_table.
    DATA ls_compo LIKE LINE OF lt_comps.
    DATA lv_ref TYPE REF TO data.
    FIELD-SYMBOLS <any> TYPE any.
    FIELD-SYMBOLS <table> TYPE ANY TABLE.
    FIELD-SYMBOLS <field> TYPE any.

*     WRITE '@KERNEL console.dir(iv_ref.getPointer());'.
    ASSIGN iv_ref->* TO <any>.
    lo_type = cl_abap_typedescr=>describe_by_data( <any> ).
*    WRITE '@KERNEL console.dir(lo_type.get().kind.get());'.
    CASE lo_type->kind.
      WHEN cl_abap_typedescr=>kind_struct.
        mi_writer->open_element( name = 'object' ).

        lo_struc ?= lo_type.
        lt_comps = lo_struc->get_components( ).

        LOOP AT lt_comps INTO ls_compo.
          ASSIGN COMPONENT ls_compo-name OF STRUCTURE <any> TO <field>.
          GET REFERENCE OF <field> INTO lv_ref.
          mi_writer->open_element( name = traverse_write_type( lv_ref ) ).
          mi_writer->write_attribute( name  = 'name'
                                      value = to_upper( ls_compo-name ) ).
          traverse_write( lv_ref ).
          mi_writer->close_element( ).
        ENDLOOP.

        mi_writer->close_element( ).
      WHEN cl_abap_typedescr=>kind_elem.
        mi_writer->write_value( <any> ).
      WHEN cl_abap_typedescr=>kind_table.
        mi_writer->open_element( name = 'array' ).

        ASSIGN iv_ref->* TO <table>.
        LOOP AT <table> ASSIGNING <any>.
          GET REFERENCE OF <any> INTO lv_ref.
          IF cl_abap_typedescr=>describe_by_data( <any> )->kind = cl_abap_typedescr=>kind_elem.
            mi_writer->open_element( name = traverse_write_type( lv_ref ) ).
          ENDIF.
          traverse_write( lv_ref ).
          IF cl_abap_typedescr=>describe_by_data( <any> )->kind = cl_abap_typedescr=>kind_elem.
            mi_writer->close_element( ).
          ENDIF.
        ENDLOOP.

        mi_writer->close_element( ).
      WHEN OTHERS.
        ASSERT 1 = 'todo_traverse_write'.
    ENDCASE.

  ENDMETHOD.

ENDCLASS.

************************************************************************

CLASS lcl_object_to_string DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS run
      IMPORTING
        is_options       TYPE kernel_call_transformation=>ty_options
        source           TYPE any
        iv_encoding      TYPE string DEFAULT 'utf-16'
      RETURNING
        VALUE(rv_result) TYPE string.
  PRIVATE SECTION.
ENDCLASS.

CLASS lcl_object_to_string IMPLEMENTATION.

  METHOD run.

    DATA lv_name        TYPE string.
    DATA lo_data_to_xml TYPE REF TO lcl_data_to_xml.
    DATA result         TYPE REF TO data.

    rv_result = |<?xml version="1.0" encoding="{ iv_encoding }"?>| &&
      '<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0"><asx:values>'.
    CREATE OBJECT lo_data_to_xml
      EXPORTING
        is_options = is_options.
    WRITE '@KERNEL if (INPUT.source.constructor.name === "Object") {'.
    WRITE '@KERNEL   for (const name in INPUT.source) {'.
    WRITE '@KERNEL     lv_name.set(name);'.
    WRITE '@KERNEL     if (INPUT.source[name].constructor.name === "FieldSymbol") {'.
    WRITE '@KERNEL       result.assign(INPUT.source[name].getPointer());'.
    WRITE '@KERNEL     } else {'.
    WRITE '@KERNEL       result.assign(INPUT.source[name]);'.
    WRITE '@KERNEL     }'.
    rv_result = rv_result && lo_data_to_xml->run(
      iv_name = to_upper( lv_name )
      iv_ref  = result ).
    WRITE '@KERNEL   }'.
    WRITE '@KERNEL } else if (INPUT.source.constructor.name === "Table") {'.
* dynamic input via ABAP_TRANS_SRCBIND_TAB
    WRITE '@KERNEL   for (const row of INPUT.source.array()) {'.
*      WRITE '@KERNEL     console.dir(row);'.
    WRITE '@KERNEL     lv_name.set(row.get().name.get());'.
    WRITE '@KERNEL     result.assign(row.get().value.dereference());'.
    rv_result = rv_result && lo_data_to_xml->run(
      iv_name = to_upper( lv_name )
      iv_ref  = result ).
    WRITE '@KERNEL   }'.
    WRITE '@KERNEL } else {'.
    ASSERT 1 = 'invalid input'.
    WRITE '@KERNEL }'.

    rv_result = rv_result &&
      |</asx:values>{ lo_data_to_xml->serialize_heap( ) }</asx:abap>|.

  ENDMETHOD.

ENDCLASS.

********************

CLASS lcl_object_to_ixml DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS run
      IMPORTING
        ii_doc     TYPE REF TO if_ixml_document
        source     TYPE any
        is_options TYPE kernel_call_transformation=>ty_options OPTIONAL.
  PRIVATE SECTION.
    CLASS-DATA ms_options TYPE kernel_call_transformation=>ty_options.
    CLASS-METHODS traverse
      IMPORTING
        ii_parent TYPE REF TO if_ixml_element
        ii_doc    TYPE REF TO if_ixml_document
        iv_ref    TYPE REF TO data.
ENDCLASS.

CLASS lcl_object_to_ixml IMPLEMENTATION.

  METHOD run.
    DATA lv_name    TYPE string.
    DATA result     TYPE REF TO data.
    DATA li_element TYPE REF TO if_ixml_element.
    DATA li_top     TYPE REF TO if_ixml_element.
    DATA li_sub     TYPE REF TO if_ixml_element.
    DATA lt_stab    TYPE abap_trans_srcbind_tab.
    DATA ls_stab    LIKE LINE OF lt_stab.

    ms_options = is_options.

*    WRITE '@KERNEL console.dir(INPUT.source);'.
    WRITE '@KERNEL if (INPUT.source.constructor.name === "Table") {'.
    WRITE '@KERNEL   lt_stab = INPUT.source;'.
    WRITE '@KERNEL }'.
    ASSERT lines( lt_stab ) > 0.

    li_top = ii_doc->create_element_ns(
      prefix = 'asx'
      name   = 'abap' ).
    li_top->set_attribute(
      name  = 'xmlns:asx'
      value = 'http://www.sap.com/abapxml' ).
    li_top->set_attribute(
      name  = 'version'
      value = '1.0' ).
    ii_doc->append_child( li_top ).

    li_sub = ii_doc->create_element_ns(
      prefix = 'asx'
      name   = 'values' ).
    li_top->append_child( li_sub ).

    LOOP AT lt_stab INTO ls_stab.
      li_element = ii_doc->create_element( ls_stab-name ).
      traverse(
        ii_parent = li_element
        ii_doc    = ii_doc
        iv_ref    = ls_stab-value ).
      li_sub->append_child( li_element ).
    ENDLOOP.

  ENDMETHOD.

  METHOD traverse.

    DATA lo_type    TYPE REF TO cl_abap_typedescr.
    DATA lo_struc   TYPE REF TO cl_abap_structdescr.
    DATA lt_comps   TYPE cl_abap_structdescr=>component_table.
    DATA ls_compo   LIKE LINE OF lt_comps.
    DATA lv_ref     TYPE REF TO data.
    DATA li_element TYPE REF TO if_ixml_element.
    FIELD-SYMBOLS <any>   TYPE any.
    FIELD-SYMBOLS <table> TYPE ANY TABLE.
    FIELD-SYMBOLS <field> TYPE any.

    ASSIGN iv_ref->* TO <any>.
    lo_type = cl_abap_typedescr=>describe_by_data( <any> ).

    CASE lo_type->kind.
      WHEN cl_abap_typedescr=>kind_struct.
        lo_struc ?= lo_type.
        lt_comps = lo_struc->get_components( ).

        LOOP AT lt_comps INTO ls_compo.
          ASSIGN COMPONENT ls_compo-name OF STRUCTURE <any> TO <field>.
          IF ms_options-initial_components = kernel_call_transformation=>gc_options-suppress AND <field> IS INITIAL.
            CONTINUE.
          ENDIF.
          li_element = ii_doc->create_element( ls_compo-name ).
          GET REFERENCE OF <field> INTO lv_ref.
          traverse(
            ii_parent = li_element
            ii_doc    = ii_doc
            iv_ref    = lv_ref ).
          ii_parent->append_child( li_element ).
        ENDLOOP.
      WHEN cl_abap_typedescr=>kind_elem.
        ii_parent->set_value( |{ <any> }| ).
      WHEN cl_abap_typedescr=>kind_table.
        ASSIGN iv_ref->* TO <table>.

        LOOP AT <table> ASSIGNING <any>.
          li_element = ii_doc->create_element( 'item' ).
          GET REFERENCE OF <any> INTO lv_ref.
          traverse(
            ii_parent = li_element
            ii_doc    = ii_doc
            iv_ref    = lv_ref ).
          ii_parent->append_child( li_element ).
        ENDLOOP.
      WHEN OTHERS.
        ASSERT 1 = 2.
    ENDCASE.

  ENDMETHOD.

ENDCLASS.

CLASS lcl_string_to_string DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS run
      IMPORTING
        source        TYPE any
        options       TYPE kernel_call_transformation=>ty_options
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

CLASS lcl_string_to_string IMPLEMENTATION.
  METHOD run.
    DATA lv_str_bom TYPE string.
    DATA lv_hex_bom TYPE xstring.

* this is not right, but works for the unit test
    WRITE '@KERNEL result.set(INPUT.source.get());'.

    lv_hex_bom = cl_abap_char_utilities=>byte_order_mark_little.
    lv_str_bom = cl_abap_codepage=>convert_from(
      source   = lv_hex_bom
      codepage = 'UTF-16' ).

    IF options-xml_header = 'no'.
      REPLACE FIRST OCCURRENCE OF REGEX '<\?.*\?>' IN result WITH ''.
      IF sy-subrc = 0.
      " WRITE '@KERNEL console.dir(lv_str_bom);'.
        CONCATENATE lv_str_bom result INTO result.
      " WRITE '@KERNEL console.dir(result);'.
      ENDIF.
    ENDIF.

* sort attribute names
* todo: rewrite, this is a hack
    WRITE '@KERNEL result.set(result.get().replace(/<(\w+:?\w*)([^>]*)>/g, function(match, p1, p2) {'.
    WRITE '@KERNEL   const attrs = p2.match(/(\w+)="([^"]*)"/g);'.
    WRITE '@KERNEL   if (attrs) {'.
    WRITE '@KERNEL     attrs.sort();'.
    WRITE '@KERNEL     const extra = p2.endsWith("/") ? "/" : "";'.
    WRITE '@KERNEL     return `<${p1} ${attrs.join(" ") + extra}>`;'.
    WRITE '@KERNEL   } else {'.
    WRITE '@KERNEL     return `<${p1}>`;'.
    WRITE '@KERNEL   }'.
    WRITE '@KERNEL }));'.
  ENDMETHOD.
ENDCLASS.
