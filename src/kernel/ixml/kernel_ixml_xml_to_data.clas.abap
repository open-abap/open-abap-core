CLASS kernel_ixml_xml_to_data DEFINITION PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS build
      IMPORTING
        iv_name TYPE string
        iv_ref  TYPE REF TO data
        ii_doc  TYPE REF TO if_ixml_document.
* forgets the objects and data references restored so far, at the start of
* every CALL TRANSFORMATION - within one call, all results share them
    CLASS-METHODS reset.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_object,
             id  TYPE string,
             ref TYPE REF TO object,
           END OF ty_object.
    TYPES: BEGIN OF ty_data,
             id  TYPE string,
             ref TYPE REF TO data,
           END OF ty_data.

    CLASS-DATA mi_heap TYPE REF TO if_ixml_element.
* the heap entries already restored: an id met again is the same object or
* data reference, not a new one
    CLASS-DATA mt_objects TYPE STANDARD TABLE OF ty_object WITH DEFAULT KEY.
    CLASS-DATA mt_data    TYPE STANDARD TABLE OF ty_data WITH DEFAULT KEY.

    CLASS-METHODS traverse
      IMPORTING
        ii_node TYPE REF TO if_ixml_node
        iv_ref  TYPE REF TO data.

    CLASS-METHODS find_href_in_heap
      IMPORTING
        VALUE(iv_href) TYPE string
      RETURNING
        VALUE(ri_node) TYPE REF TO if_ixml_node.

* a data object of the type the element in the heap is named after, unbound
* when the name is not known
    CLASS-METHODS create_by_heap_type
      IMPORTING
        ii_heap        TYPE REF TO if_ixml_node
      RETURNING
        VALUE(rr_data) TYPE REF TO data.

    CLASS-METHODS get_attribute_int
      IMPORTING
        ii_node         TYPE REF TO if_ixml_node
        iv_name         TYPE string
      RETURNING
        VALUE(rv_value) TYPE i.
ENDCLASS.

CLASS kernel_ixml_xml_to_data IMPLEMENTATION.

  METHOD reset.
    CLEAR mt_objects.
    CLEAR mt_data.
  ENDMETHOD.

  METHOD build.

    DATA li_first    TYPE REF TO if_ixml_element.
    DATA li_node     TYPE REF TO if_ixml_node.
    DATA lv_name     TYPE string.
    DATA li_iterator TYPE REF TO if_ixml_node_iterator.

    mi_heap = ii_doc->find_from_name_ns( 'heap' ).
*    WRITE '@KERNEL console.dir(this.mi_heap);'.

    li_first ?= ii_doc->get_root( )->get_first_child( ).

    li_node = li_first->find_from_name_ns(
      name      = iv_name
      depth     = 0
      namespace = '' ).
    IF li_node IS NOT INITIAL.
      traverse( ii_node = li_node
                iv_ref  = iv_ref ).
    ENDIF.
  ENDMETHOD.

  METHOD get_attribute_int.
    DATA li_attribute TYPE REF TO if_ixml_node.

    li_attribute = ii_node->get_attributes( )->get_named_item_ns( iv_name ).
    IF li_attribute IS NOT INITIAL.
      rv_value = li_attribute->get_value( ).
    ENDIF.
  ENDMETHOD.

  METHOD create_by_heap_type.
* the names asXML gives the types, see the ABAP keyword documentation,
* "asXML - Anonymous Data Objects"

    DATA lv_uri      TYPE string.
    DATA lv_name     TYPE string.
    DATA lv_pool     TYPE string.
    DATA lv_class    TYPE string.
    DATA lv_type     TYPE string.
    DATA lv_length   TYPE i.
    DATA lv_decimals TYPE i.

    lv_uri = ii_heap->get_namespace_uri( ).
    lv_name = ii_heap->get_name( ).

    TRY.
        CASE lv_uri.
          WHEN 'http://www.w3.org/2001/XMLSchema'.
            CASE lv_name.
              WHEN 'int'.
                CREATE DATA rr_data TYPE i.
              WHEN 'long'.
                CREATE DATA rr_data TYPE int8.
              WHEN 'double'.
                CREATE DATA rr_data TYPE f.
              WHEN 'string'.
                CREATE DATA rr_data TYPE string.
              WHEN 'base64Binary'.
                CREATE DATA rr_data TYPE xstring.
            ENDCASE.
          WHEN 'http://www.sap.com/abapxml/types/built-in'.
            CASE lv_name.
              WHEN 'date'.
                CREATE DATA rr_data TYPE d.
              WHEN 'time'.
                CREATE DATA rr_data TYPE t.
              WHEN 'string'.
                lv_length = get_attribute_int( ii_node = ii_heap
                                               iv_name = 'maxLength' ).
                IF lv_length > 0.
                  CREATE DATA rr_data TYPE c LENGTH lv_length.
                ENDIF.
              WHEN 'digits'.
                lv_length = get_attribute_int( ii_node = ii_heap
                                               iv_name = 'maxLength' ).
                IF lv_length > 0.
                  CREATE DATA rr_data TYPE n LENGTH lv_length.
                ENDIF.
              WHEN 'base64Binary'.
                lv_length = get_attribute_int( ii_node = ii_heap
                                               iv_name = 'maxLength' ).
                IF lv_length > 0.
                  CREATE DATA rr_data TYPE x LENGTH lv_length.
                ENDIF.
              WHEN 'decimal'.
                lv_length = ( get_attribute_int( ii_node = ii_heap
                                                 iv_name = 'totalDigits' ) + 1 ) / 2.
                lv_decimals = get_attribute_int( ii_node = ii_heap
                                                 iv_name = 'fractionDigits' ).
                IF lv_length > 0.
                  CREATE DATA rr_data TYPE p LENGTH lv_length DECIMALS lv_decimals.
                ENDIF.
            ENDCASE.
          WHEN 'http://www.sap.com/abapxml/types/dictionary'.
            CREATE DATA rr_data TYPE (lv_name).
          WHEN OTHERS.
            IF lv_uri CP 'http://www.sap.com/abapxml/types/class-pool/*'.
              lv_pool = lv_uri.
              REPLACE FIRST OCCURRENCE OF 'http://www.sap.com/abapxml/types/class-pool/' IN lv_pool WITH ''.
              SPLIT lv_name AT '.' INTO lv_class lv_type.
              IF lv_class = lv_pool.
                lv_name = |{ lv_class }=>{ lv_type }|.
                CREATE DATA rr_data TYPE (lv_name).
              ELSEIF lv_type IS NOT INITIAL.
* a local class, the runtime knows it by the class pool it is defined in
                WRITE '@KERNEL const local = abap.Classes["CLAS-" + lv_pool.get() + "-" + lv_class.get()];'.
                WRITE '@KERNEL if (local?.[lv_type.get().toLowerCase()] !== undefined) {'.
                WRITE '@KERNEL   rr_data.assign(local[lv_type.get().toLowerCase()].clone());'.
                WRITE '@KERNEL }'.
              ENDIF.
            ENDIF.
        ENDCASE.
      CATCH cx_sy_create_data_error.
        CLEAR rr_data.
    ENDTRY.

  ENDMETHOD.

  METHOD find_href_in_heap.

    DATA li_iterator TYPE REF TO if_ixml_node_iterator.
    DATA li_child    TYPE REF TO if_ixml_node.
    DATA lv_id       TYPE string.

    REPLACE FIRST OCCURRENCE OF '#' IN iv_href WITH ''.
    ASSERT mi_heap IS NOT INITIAL.
    ASSERT iv_href IS NOT INITIAL.

    li_iterator = mi_heap->get_children( )->create_iterator( ).

    DO.
      li_child = li_iterator->get_next( ).
      IF li_child IS INITIAL.
        EXIT. " current loop
      ENDIF.
      lv_id = li_child->get_attributes( )->get_named_item_ns( 'id' )->get_value( ).
      IF lv_id = iv_href.
        ri_node = li_child.
        RETURN.
      ENDIF.
    ENDDO.

    ASSERT 1 = 'not found in heap'.

  ENDMETHOD.

  METHOD traverse.

    DATA lo_type     TYPE REF TO cl_abap_typedescr.
    DATA li_child    TYPE REF TO if_ixml_node.
    DATA li_heap     TYPE REF TO if_ixml_node.
    DATA li_iname    TYPE REF TO if_ixml_node.
    DATA lv_name     TYPE string.
    DATA li_iterator TYPE REF TO if_ixml_node_iterator.
    DATA lv_ref      TYPE REF TO data.
    DATA lv_value    TYPE string.
    DATA li_href     TYPE REF TO if_ixml_node.
    DATA ls_object   TYPE ty_object.
    DATA ls_data     TYPE ty_data.
    DATA lo_object   TYPE REF TO object.
    DATA lv_is_oref  TYPE abap_bool.
    DATA lv_generic  TYPE abap_bool.
    DATA lr_typed    TYPE REF TO data.

    FIELD-SYMBOLS <any>   TYPE any.
    FIELD-SYMBOLS <field> TYPE any.
    FIELD-SYMBOLS <tab>   TYPE ANY TABLE.
    FIELD-SYMBOLS <ref>   TYPE any.

    ASSIGN iv_ref->* TO <ref>.
    lo_type = cl_abap_typedescr=>describe_by_data( <ref> ).
    CASE lo_type->kind.
      WHEN cl_abap_typedescr=>kind_struct.
        ASSIGN iv_ref->* TO <any>.
        li_iterator = ii_node->get_children( )->create_iterator( ).
        DO.
          li_child = li_iterator->get_next( ).
          IF li_child IS INITIAL.
            EXIT. " current loop
          ENDIF.
          lv_name = li_child->get_name( ).
          ASSIGN COMPONENT lv_name OF STRUCTURE <any> TO <field>.
          IF sy-subrc = 0.
            GET REFERENCE OF <field> INTO lv_ref.
            traverse( ii_node = li_child
                      iv_ref  = lv_ref ).
          ENDIF.
        ENDDO.
      WHEN cl_abap_typedescr=>kind_elem.
        li_child = ii_node->get_first_child( ).
        IF li_child IS NOT INITIAL.
          ASSIGN iv_ref->* TO <any>.
          <any> = li_child->get_value( ).
        ENDIF.
      WHEN cl_abap_typedescr=>kind_table.
        ASSIGN iv_ref->* TO <tab>.
* the node replaces the content of the table, also when it has no rows
        CLEAR <tab>.
        li_iterator = ii_node->get_children( )->create_iterator( ).
        DO.
          li_child = li_iterator->get_next( ).
          IF li_child IS INITIAL.
            EXIT. " current loop
          ENDIF.
          CREATE DATA lv_ref LIKE LINE OF <tab>.
          ASSIGN lv_ref->* TO <any>.
          traverse( ii_node = li_child
                    iv_ref  = lv_ref ).
          INSERT <any> INTO TABLE <tab>.
        ENDDO.
      WHEN cl_abap_typedescr=>kind_ref.
        ASSIGN iv_ref->* TO <any>.
        IF <any> IS INITIAL.
          " WRITE '@KERNEL lv_rtti_name.set(fs_any_.getPointer().RTTIName);'.
          " lv_internal = kernel_internal_name=>rtti_to_internal( lv_rtti_name ).
          " WRITE '@KERNEL fs_any_.pointer.value = new abap.Classes[lv_internal.get()]();'.

          li_href = ii_node->get_attributes( )->get_named_item_ns( 'href' ).
          IF li_href IS INITIAL.
            RETURN.
          ENDIF.
          lv_value = li_href->get_value( ).
          ASSERT lv_value IS NOT INITIAL.

          READ TABLE mt_objects INTO ls_object WITH KEY id = lv_value.
          IF sy-subrc = 0.
            <any> ?= ls_object-ref.
            RETURN.
          ENDIF.
          READ TABLE mt_data INTO ls_data WITH KEY id = lv_value.
          IF sy-subrc = 0.
            <any> ?= ls_data-ref.
            RETURN.
          ENDIF.

          li_heap = find_href_in_heap( lv_value ).

* the key of a heap element is any name, object or data reference follows from
* the type of the reference variable
          lv_is_oref = boolc( lo_type->type_kind = cl_abap_typedescr=>typekind_oref ).

          li_iname = li_heap->get_attributes( )->get_named_item_ns( 'internalName' ).
          IF li_iname IS INITIAL AND lv_is_oref = abap_true.
* then its a non serializable object, not to be instantiated
            RETURN.
          ENDIF.

          IF lv_is_oref = abap_true.
            lv_value = li_iname->get_value( ).
            ASSERT lv_value IS NOT INITIAL.
*          WRITE '@KERNEL console.dir(lv_value);'.
            WRITE '@KERNEL fs_any_.pointer.value = new abap.Classes[lv_value.get()]();'.
* known before its attributes are restored, so a reference back to it finds it
            ls_object-id = li_href->get_value( ).
            ls_object-ref = <any>.
            APPEND ls_object TO mt_objects.

          " li_child = ii_node->get_attributes( )->get_named_item_ns( 'href' ).
          " WRITE '@KERNEL console.dir(ii_node.get());'.

            " through OBJECT: the reference may be typed with an interface, which reaches
            " only the components of that interface, not the attributes of the class
            lo_object = <any>.
            li_iterator = li_heap->get_first_child( )->get_children( )->create_iterator( ).
            DO.
              li_child = li_iterator->get_next( ).
              IF li_child IS INITIAL.
                EXIT. " current loop
              ENDIF.
              lv_name = li_child->get_name( ).
              REPLACE FIRST OCCURRENCE OF '.' IN lv_name WITH '~'.

              ASSIGN lo_object->(lv_name) TO <field>.
              IF sy-subrc = 0.
                GET REFERENCE OF <field> INTO lv_ref.
                traverse( ii_node = li_child
                          iv_ref  = lv_ref ).
              ENDIF.
            ENDDO.
          ELSE.
* its a data reference
            " WRITE / lv_value.
            " WRITE '@KERNEL console.dir(fs_any_);'.
* a generic REF TO data takes the type written in the heap, a typed one keeps its own
            WRITE '@KERNEL lv_generic.set(fs_any_.getPointer().isGeneric?.() === true || fs_any_.getPointer().getType?.() === undefined ? "X" : " ");'.
            IF lv_generic = abap_true.
              lr_typed = create_by_heap_type( li_heap ).
            ENDIF.
            IF lr_typed IS BOUND.
              <any> = lr_typed.
            ELSE.
              CREATE DATA <any>.
            ENDIF.
            ls_data-id = li_href->get_value( ).
            ls_data-ref = <any>.
            APPEND ls_data TO mt_data.
            " WRITE '@KERNEL console.dir(fs_any_);'.

            li_child = li_heap->get_first_child( ).
            GET REFERENCE OF <any> INTO lv_ref.

            " WRITE '@KERNEL console.dir(lv_ref);'.
            traverse( ii_node = li_child
                      iv_ref  = <any> ).
          ENDIF.
        ELSE.
          ASSERT 1 = 'todo_ref2'.
        ENDIF.
      WHEN OTHERS.
        WRITE '@KERNEL console.dir(lo_type.get().kind.get());'.
        ASSERT 1 = 'todo'.
    ENDCASE.

  ENDMETHOD.

ENDCLASS.