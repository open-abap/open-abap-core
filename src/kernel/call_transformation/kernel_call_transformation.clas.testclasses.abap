CLASS lcl_empty DEFINITION.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
ENDCLASS.
CLASS lcl_empty IMPLEMENTATION.
ENDCLASS.

CLASS lcl_not_serializable DEFINITION.
  PUBLIC SECTION.
    DATA foo TYPE i.
ENDCLASS.
CLASS lcl_not_serializable IMPLEMENTATION.
ENDCLASS.

CLASS lcl_holds_not_serializable DEFINITION.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    DATA ref TYPE REF TO lcl_not_serializable.
ENDCLASS.
CLASS lcl_holds_not_serializable IMPLEMENTATION.
ENDCLASS.

CLASS lcl_attribute DEFINITION.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    DATA foo TYPE i.
ENDCLASS.
CLASS lcl_attribute IMPLEMENTATION.
ENDCLASS.

INTERFACE lif_intf.
  INTERFACES if_serializable_object.
  DATA id TYPE string.
ENDINTERFACE.

CLASS lcl_impl DEFINITION.
  PUBLIC SECTION.
    INTERFACES lif_intf.
    DATA bar TYPE i.
ENDCLASS.
CLASS lcl_impl IMPLEMENTATION.
ENDCLASS.

CLASS lcl_multi DEFINITION.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    DATA foo TYPE i.
    DATA bar TYPE i.
ENDCLASS.
CLASS lcl_multi IMPLEMENTATION.
ENDCLASS.

CLASS lcl_nested DEFINITION.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    DATA moo TYPE i.
    DATA bar TYPE REF TO lcl_attribute.
ENDCLASS.
CLASS lcl_nested IMPLEMENTATION.
ENDCLASS.

CLASS lcl_table DEFINITION.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    TYPES: BEGIN OF ty_msg,
             title       TYPE string,
             description TYPE string,
           END OF ty_msg.
    DATA itab TYPE STANDARD TABLE OF ty_msg WITH DEFAULT KEY.
ENDCLASS.
CLASS lcl_table IMPLEMENTATION.
ENDCLASS.

CLASS lcl_static DEFINITION.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    CLASS-DATA static_foo TYPE string.
ENDCLASS.
CLASS lcl_static IMPLEMENTATION.
ENDCLASS.

CLASS lcl_ref_table DEFINITION.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    TYPES ty_table TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA attri TYPE REF TO ty_table.
ENDCLASS.
CLASS lcl_ref_table IMPLEMENTATION.
ENDCLASS.

CLASS lcl_ref_data DEFINITION.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    DATA attri TYPE REF TO data.
ENDCLASS.
CLASS lcl_ref_data IMPLEMENTATION.
ENDCLASS.

CLASS lcl_linked DEFINITION.
  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    DATA foo TYPE i.
    DATA other TYPE REF TO lcl_linked.
ENDCLASS.
CLASS lcl_linked IMPLEMENTATION.
ENDCLASS.

***********************************************

CLASS ltcl_call_transformation DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.

    METHODS render_ixml
      IMPORTING ii_doc        TYPE REF TO if_ixml_document
      RETURNING VALUE(rv_xml) TYPE string.

    METHODS test1_xml FOR TESTING RAISING cx_static_check.
    METHODS test2_xml FOR TESTING RAISING cx_static_check.
    METHODS test3_xml FOR TESTING RAISING cx_static_check.
    METHODS test4_xml FOR TESTING RAISING cx_static_check.

    METHODS test1_json FOR TESTING RAISING cx_static_check.
    METHODS test2_json_fs FOR TESTING RAISING cx_static_check.
    METHODS test3_json_table FOR TESTING RAISING cx_static_check.
    METHODS test3_json_table_fs FOR TESTING RAISING cx_static_check.
    METHODS invalid_input FOR TESTING RAISING cx_static_check.
    METHODS empty_input FOR TESTING RAISING cx_static_check.
    METHODS parse_escaped_quotes FOR TESTING RAISING cx_static_check.
    METHODS escape_char_data FOR TESTING RAISING cx_static_check.
    METHODS escape_char_data_roundtrip FOR TESTING RAISING cx_static_check.
    METHODS escape_entity_text_roundtrip FOR TESTING RAISING cx_static_check.
    METHODS blank_only_roundtrip FOR TESTING RAISING cx_static_check.
    METHODS newline_only_roundtrip FOR TESTING RAISING cx_static_check.
    METHODS newline_roundtrip FOR TESTING RAISING cx_static_check.
    METHODS to_string_simple FOR TESTING RAISING cx_static_check.
    METHODS to_string_empty FOR TESTING RAISING cx_static_check.
    METHODS to_string_array FOR TESTING RAISING cx_static_check.

    METHODS convert_json_to_sxml
      IMPORTING iv_json       TYPE string
      RETURNING VALUE(rv_xml) TYPE string
      RAISING cx_static_check.

    METHODS json_to_sxml1 FOR TESTING RAISING cx_static_check.
    METHODS ref_to_xml FOR TESTING RAISING cx_static_check.
    METHODS empty_object_to_xml FOR TESTING RAISING cx_static_check.
    METHODS attr_object_to_xml FOR TESTING RAISING cx_static_check.
    METHODS empty_obj_in_structure FOR TESTING RAISING cx_static_check.
    METHODS obj_to_xml_to_obj FOR TESTING RAISING cx_static_check.
    METHODS obj_to_xml_to_obj_nested FOR TESTING RAISING cx_static_check.
    METHODS obj_to_xml_to_obj_intf FOR TESTING RAISING cx_static_check.
    METHODS obj_to_xml_to_obj_empty FOR TESTING RAISING cx_static_check.
    METHODS structure_and_field FOR TESTING RAISING cx_static_check.
    METHODS obj_to_xml_multi FOR TESTING RAISING cx_static_check.
    METHODS two_obj FOR TESTING RAISING cx_static_check.
    METHODS nested_obj FOR TESTING RAISING cx_static_check.
    METHODS ref_table FOR TESTING RAISING cx_static_check.
    METHODS empty_back_to_data FOR TESTING RAISING cx_static_check.
    METHODS obj_with_table FOR TESTING RAISING cx_static_check.
    METHODS obj_static_attr FOR TESTING RAISING cx_static_check.
    METHODS dynamic_source FOR TESTING RAISING cx_static_check.
    METHODS dynamic_source_ixml FOR TESTING RAISING cx_static_check.
    METHODS dynamic_source_ixml_structured FOR TESTING RAISING cx_static_check.
    METHODS dynamic_source_ixml_char FOR TESTING RAISING cx_static_check.
    METHODS suppress1 FOR TESTING RAISING cx_static_check.
    METHODS suppress2 FOR TESTING RAISING cx_static_check.
    METHODS suppress3 FOR TESTING RAISING cx_static_check.
    METHODS xml_to_xml FOR TESTING RAISING cx_static_check.
    METHODS xml_to_xml_rm_header FOR TESTING RAISING cx_static_check.
    METHODS xml_to_xml_rm_header_bom FOR TESTING RAISING cx_static_check.
    METHODS xml_to_xml_sort_attributes1 FOR TESTING RAISING cx_static_check.
    METHODS xml_to_xml_sort_attributes2 FOR TESTING RAISING cx_static_check.
    METHODS byte_order_mark_big FOR TESTING RAISING cx_static_check.
    METHODS byte_order_mark_little FOR TESTING RAISING cx_static_check.
    METHODS dot_abapgit FOR TESTING RAISING cx_static_check.
    METHODS suppress_in_ixml_doc FOR TESTING RAISING cx_static_check.
    METHODS data_to_xstring FOR TESTING RAISING cx_static_check.
    METHODS xstring_to_data FOR TESTING RAISING cx_static_check.
    METHODS xstring_bom_to_data FOR TESTING RAISING cx_static_check.
    METHODS xstring_json_to_data FOR TESTING RAISING cx_static_check.
    METHODS xstring_roundtrip_utf8 FOR TESTING RAISING cx_static_check.
    METHODS obj_to_xstring_to_obj FOR TESTING RAISING cx_static_check.
    METHODS ref_unnamed_table_raises FOR TESTING RAISING cx_static_check.
    METHODS ref_unnamed_struc_raises FOR TESTING RAISING cx_static_check.
    METHODS ref_unnamed_in_obj_raises FOR TESTING RAISING cx_static_check.
    METHODS not_serializable_raises FOR TESTING RAISING cx_static_check.
    METHODS not_serializable_in_struc FOR TESTING RAISING cx_static_check.
    METHODS not_serializable_attribute FOR TESTING RAISING cx_static_check.
    METHODS not_serializable_from_xml FOR TESTING RAISING cx_static_check.
    METHODS ref_unnamed_ignored FOR TESTING RAISING cx_static_check.
    METHODS ref_unnamed_in_obj_ignored FOR TESTING RAISING cx_static_check.
    METHODS ref_unnamed_elementary FOR TESTING RAISING cx_static_check.
    METHODS options_reset_per_call FOR TESTING RAISING cx_static_check.
    METHODS obj_cycle FOR TESTING RAISING cx_static_check.
    METHODS obj_self_reference FOR TESTING RAISING cx_static_check.
    METHODS obj_referenced_twice FOR TESTING RAISING cx_static_check.
    METHODS data_ref_referenced_twice FOR TESTING RAISING cx_static_check.
    METHODS obj_twice_new_per_call FOR TESTING RAISING cx_static_check.
    METHODS data_ref_in_structure FOR TESTING RAISING cx_static_check.
    METHODS data_ref_in_table_line FOR TESTING RAISING cx_static_check.
    METHODS data_ref_ddic_structure FOR TESTING RAISING cx_static_check.
    METHODS data_ref_elementary FOR TESTING RAISING cx_static_check.
    METHODS data_ref_global_class_type FOR TESTING RAISING cx_static_check.
    METHODS obj_any_heap_key FOR TESTING RAISING cx_static_check.
    METHODS data_ref_any_heap_key FOR TESTING RAISING cx_static_check.
    METHODS empty_table_clears_strings FOR TESTING RAISING cx_static_check.
    METHODS empty_table_clears_structs FOR TESTING RAISING cx_static_check.
    METHODS self_closing_table_clears FOR TESTING RAISING cx_static_check.
    METHODS table_rows_replace_target FOR TESTING RAISING cx_static_check.

    TYPES: BEGIN OF ty_line,
             name TYPE c LENGTH 30,
           END OF ty_line.
    TYPES ty_lines TYPE STANDARD TABLE OF ty_line WITH EMPTY KEY.
    TYPES: BEGIN OF ty_root,
             top TYPE REF TO data,
           END OF ty_root.
    TYPES ty_roots TYPE STANDARD TABLE OF ty_root WITH EMPTY KEY.
ENDCLASS.

CLASS ltcl_call_transformation IMPLEMENTATION.

  METHOD render_ixml.

    DATA li_ixml     TYPE REF TO if_ixml.
    DATA li_ostream  TYPE REF TO if_ixml_ostream.
    DATA li_renderer TYPE REF TO if_ixml_renderer.
    DATA li_factory  TYPE REF TO if_ixml_stream_factory.

    li_ixml = cl_ixml=>create( ).
    li_factory = li_ixml->create_stream_factory( ).
    li_ostream = li_factory->create_ostream_cstring( rv_xml ).
    li_renderer = li_ixml->create_renderer(
      ostream  = li_ostream
      document = ii_doc ).
    li_renderer->render( ).

  ENDMETHOD.

  METHOD test4_xml.

    DATA lv_xml TYPE string.
    DATA: BEGIN OF rs_repo,
            empty TYPE string,
          END OF rs_repo.

    lv_xml = |<?xml version="1.0" encoding="utf-16"?>| &&
      |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0"><asx:values>| &&
      |<REPO><EMPTY/></REPO>| &&
      |</asx:values></asx:abap>|.

    CALL TRANSFORMATION id
      OPTIONS value_handling = 'accept_data_loss'
      SOURCE XML lv_xml
      RESULT repo = rs_repo.

  ENDMETHOD.

  METHOD test3_xml.
    DATA lv_xml TYPE string.
    DATA: BEGIN OF rs_repo,
            url         TYPE string,
            branch_name TYPE string,
          END OF rs_repo.

    lv_xml = |<?xml version="1.0" encoding="utf-16"?><asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0"><asx:values>| &&
      |<REPO><URL>https://github.com/abapGit/abapGit</URL><BRANCH_NAME></BRANCH_NAME></REPO>| &&
      |</asx:values></asx:abap>|.

    CALL TRANSFORMATION id
      OPTIONS value_handling = 'accept_data_loss'
      SOURCE XML lv_xml
      RESULT repo = rs_repo.

    cl_abap_unit_assert=>assert_equals(
      act = rs_repo-url
      exp = 'https://github.com/abapGit/abapGit' ).
    cl_abap_unit_assert=>assert_equals(
      act = rs_repo-branch_name
      exp = '' ).
  ENDMETHOD.

  METHOD to_string_simple.
    DATA lv_actual TYPE string.
    DATA lv_expected TYPE string.
    DATA: BEGIN OF ls_xml,
            field TYPE i,
          END OF ls_xml.

    CALL TRANSFORMATION id
      SOURCE repo = ls_xml
      RESULT XML lv_actual.
* note the byte order mark,
    lv_expected = |*<?xml version="1.0" encoding="utf-16"?>| &&
      |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">| &&
      |<asx:values><REPO><FIELD>0</FIELD></REPO></asx:values>| &&
      |</asx:abap>|.
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_actual
      exp = lv_expected ).
  ENDMETHOD.

  METHOD to_string_empty.
    DATA lv_actual   TYPE string.
    DATA lv_expected TYPE string.
    DATA: BEGIN OF ls_xml,
            field TYPE string,
          END OF ls_xml.

    CALL TRANSFORMATION id
      SOURCE repo = ls_xml
      RESULT XML lv_actual.

    lv_expected = |*<FIELD/>*|.
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_actual
      exp = lv_expected ).
  ENDMETHOD.

  METHOD to_string_array.
    DATA lv_actual TYPE string.
    DATA lv_expected TYPE string.
    DATA lt_xml TYPE STANDARD TABLE OF string WITH DEFAULT KEY.

    APPEND 'foo' TO lt_xml.
    CALL TRANSFORMATION id
      SOURCE table = lt_xml
      RESULT XML lv_actual.
* note the byte order mark,
    lv_expected = |*<?xml version="1.0" encoding="utf-16"?>| &&
      |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">| &&
      |<asx:values><TABLE><item>foo</item></TABLE></asx:values>| &&
      |</asx:abap>|.
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_actual
      exp = lv_expected ).
  ENDMETHOD.

  METHOD parse_escaped_quotes.
    DATA lv_response TYPE string.
    DATA lv_foo      TYPE string.
    lv_response = '{"FOO": "\""}'.
    CALL TRANSFORMATION id
      SOURCE XML lv_response
      RESULT foo = lv_foo.
    cl_abap_unit_assert=>assert_equals(
      act = lv_foo
      exp = |"| ).
  ENDMETHOD.

  METHOD escape_char_data.
    DATA lv_actual   TYPE string.
    DATA lv_expected TYPE string.
    DATA: BEGIN OF ls_xml,
            field TYPE string,
          END OF ls_xml.

    ls_xml-field = 'a <= b & c > d'.

    CALL TRANSFORMATION id
      SOURCE repo = ls_xml
      RESULT XML lv_actual.

    lv_expected = |*<FIELD>a &lt;= b &amp; c &gt; d</FIELD>*|.
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_actual
      exp = lv_expected ).
  ENDMETHOD.

  METHOD escape_char_data_roundtrip.
    DATA lv_xml TYPE string.
    DATA: BEGIN OF ls_data,
            field TYPE string,
          END OF ls_data.

    ls_data-field = 'a <= b & c > d'.

    CALL TRANSFORMATION id
      SOURCE data = ls_data
      RESULT XML lv_xml.

    CLEAR ls_data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = ls_data.

    cl_abap_unit_assert=>assert_equals(
      act = ls_data-field
      exp = 'a <= b & c > d' ).
  ENDMETHOD.

  METHOD escape_entity_text_roundtrip.
* a value that literally contains an entity must not be unescaped twice
    DATA lv_xml TYPE string.
    DATA: BEGIN OF ls_data,
            field TYPE string,
          END OF ls_data.

    ls_data-field = 'literal &lt; entity'.

    CALL TRANSFORMATION id
      SOURCE data = ls_data
      RESULT XML lv_xml.

    CLEAR ls_data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = ls_data.

    cl_abap_unit_assert=>assert_equals(
      act = ls_data-field
      exp = 'literal &lt; entity' ).
  ENDMETHOD.

  METHOD newline_roundtrip.
* a line break inside a value must survive the roundtrip
    DATA lv_xml TYPE string.
    DATA lv_exp TYPE string.
    DATA: BEGIN OF ls_data,
            field TYPE string,
          END OF ls_data.

    lv_exp = |a{ cl_abap_char_utilities=>newline }b|.
    ls_data-field = lv_exp.

    CALL TRANSFORMATION id
      SOURCE data = ls_data
      RESULT XML lv_xml.

    CLEAR ls_data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = ls_data.

    cl_abap_unit_assert=>assert_equals(
      act = ls_data-field
      exp = lv_exp ).
  ENDMETHOD.

  METHOD blank_only_roundtrip.
* a value of one blank is content, not formatting
    DATA lv_xml TYPE string.
    DATA: BEGIN OF ls_data,
            field TYPE string,
          END OF ls_data.

    ls_data-field = ` `.

    CALL TRANSFORMATION id
      SOURCE data = ls_data
      RESULT XML lv_xml.

    CLEAR ls_data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = ls_data.

    cl_abap_unit_assert=>assert_equals(
      act = ls_data-field
      exp = ` ` ).
  ENDMETHOD.

  METHOD newline_only_roundtrip.
    DATA lv_xml TYPE string.
    DATA lv_exp TYPE string.
    DATA: BEGIN OF ls_data,
            field TYPE string,
          END OF ls_data.

    lv_exp = cl_abap_char_utilities=>newline.
    ls_data-field = lv_exp.

    CALL TRANSFORMATION id
      SOURCE data = ls_data
      RESULT XML lv_xml.

    CLEAR ls_data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = ls_data.

    cl_abap_unit_assert=>assert_equals(
      act = ls_data-field
      exp = lv_exp ).
  ENDMETHOD.

  METHOD convert_json_to_sxml.
    DATA lo_writer TYPE REF TO cl_sxml_string_writer.
    lo_writer = cl_sxml_string_writer=>create( ).
    CALL TRANSFORMATION id SOURCE XML iv_json RESULT XML lo_writer.
    rv_xml = cl_abap_conv_codepage=>create_in( )->convert( lo_writer->get_output( ) ).
  ENDMETHOD.

  METHOD json_to_sxml1.
    DATA lv_xml TYPE string.
* todo
*    lv_xml = convert_json_to_sxml( '{}' ).
*    WRITE '@KERNEL console.dir(lv_xml.get());'.
*    cl_abap_unit_assert=>assert_equals(
*      act = lv_xml
*      exp = '<object/>' ).
  ENDMETHOD.

  METHOD test3_json_table.
    TYPES: BEGIN OF ty_message,
             field TYPE i,
             val   TYPE string,
           END OF ty_message.
    DATA tab TYPE STANDARD TABLE OF ty_message WITH DEFAULT KEY.
    DATA row LIKE LINE OF tab.
    DATA lv_input TYPE string.
    lv_input = '{"DATA": [{"FIELD": 321, "VAL": "hello"}]}'.
    CALL TRANSFORMATION id SOURCE XML lv_input RESULT data = tab.
    cl_abap_unit_assert=>assert_equals(
      act = lines( tab )
      exp = 1 ).
    READ TABLE tab INDEX 1 INTO row.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = row-field
      exp = 321 ).
    cl_abap_unit_assert=>assert_equals(
      act = row-val
      exp = 'hello' ).
  ENDMETHOD.

  METHOD test3_json_table_fs.
    TYPES: BEGIN OF ty_message,
             field TYPE i,
           END OF ty_message.
    DATA tab TYPE STANDARD TABLE OF ty_message WITH DEFAULT KEY.
    DATA row LIKE LINE OF tab.
    FIELD-SYMBOLS <fs> TYPE any.
    DATA lv_input TYPE string.
    lv_input = '{"DATA": [{"FIELD": 321}]}'.
    ASSIGN tab TO <fs>.
    CALL TRANSFORMATION id SOURCE XML lv_input RESULT data = <fs>.
    cl_abap_unit_assert=>assert_equals(
      act = lines( tab )
      exp = 1 ).
    READ TABLE tab INDEX 1 INTO row.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = row-field
      exp = 321 ).
  ENDMETHOD.

  METHOD test2_json_fs.

    DATA: BEGIN OF ls_message,
            field TYPE i,
          END OF ls_message.
    FIELD-SYMBOLS <fs> LIKE ls_message.
    DATA lv_input TYPE string.
    lv_input = '{"DATA": {"FIELD": 321}}'.
    ASSIGN ls_message TO <fs>.

    CALL TRANSFORMATION id SOURCE XML lv_input RESULT data = <fs>.

    cl_abap_unit_assert=>assert_equals(
      act = <fs>-field
      exp = 321 ).

  ENDMETHOD.

  METHOD test1_json.

    DATA: BEGIN OF ls_message,
            field TYPE i,
          END OF ls_message.
    DATA lv_input TYPE string.
    lv_input = '{"DATA": {"FIELD": 321}}'.

    CALL TRANSFORMATION id SOURCE XML lv_input RESULT data = ls_message.

    cl_abap_unit_assert=>assert_equals(
      act = ls_message-field
      exp = 321 ).

  ENDMETHOD.

  METHOD empty_input.
    DATA ls_message TYPE i.
    DATA lv_input   TYPE string.
    lv_input = ''.
    TRY.
        CALL TRANSFORMATION id SOURCE XML lv_input RESULT data = ls_message.
      CATCH cx_xslt_runtime_error.
    ENDTRY.
  ENDMETHOD.

  METHOD invalid_input.
    DATA ls_message TYPE i.
    DATA lv_json    TYPE string.
    lv_json = 'invalid'.
    TRY.
        CALL TRANSFORMATION id SOURCE XML lv_json RESULT data = ls_message.
        cl_abap_unit_assert=>fail( ).
      CATCH cx_xslt_format_error.
        RETURN.
    ENDTRY.
  ENDMETHOD.

  METHOD test1_xml.
    DATA lv_xml TYPE string.
    DATA: BEGIN OF ls_foo,
            foo TYPE i,
          END OF ls_foo.

    lv_xml = |<?xml version="1.0" encoding="utf-16"?>\n| &&
      |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">\n| &&
      | <asx:values>\n| &&
      |  <DATA>\n| &&
      |   <FOO>2</FOO>\n| &&
      |  </DATA>\n| &&
      | </asx:values>\n| &&
      |</asx:abap>|.

    CALL TRANSFORMATION id SOURCE XML lv_xml RESULT data = ls_foo.

    cl_abap_unit_assert=>assert_equals(
      act = ls_foo-foo
      exp = 2 ).
  ENDMETHOD.

  METHOD test2_xml.

    DATA li_git            TYPE REF TO if_ixml_element.
    DATA li_abap           TYPE REF TO if_ixml_node.
    DATA li_stream_factory TYPE REF TO if_ixml_stream_factory.
    DATA li_istream        TYPE REF TO if_ixml_istream.
    DATA li_element        TYPE REF TO if_ixml_element.
    DATA li_version        TYPE REF TO if_ixml_node.
    DATA li_parser         TYPE REF TO if_ixml_parser.
    DATA lv_xml            TYPE string.
    DATA mi_ixml           TYPE REF TO if_ixml.
    DATA mi_xml_doc        TYPE REF TO if_ixml_document.
    DATA lt_rtab           TYPE abap_trans_resbind_tab.
    FIELD-SYMBOLS <ls_rtab> LIKE LINE OF lt_rtab.

    DATA: BEGIN OF ls_data,
            foo TYPE i,
          END OF ls_data.

    lv_xml = |<?xml version="1.0" encoding="utf-16"?>\n| &&
      |<abapGit version="v1.0.0">\n| &&
      | <asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">\n| &&
      |  <asx:values>\n| &&
      |   <DATA>\n| &&
      |    <FOO>2</FOO>\n| &&
      |   </DATA>\n| &&
      |  </asx:values>\n| &&
      | </asx:abap>\n| &&
      |</abapGit>|.

    mi_ixml     = cl_ixml=>create( ).
    mi_xml_doc  = mi_ixml->create_document( ).

    li_stream_factory = mi_ixml->create_stream_factory( ).
    li_istream = li_stream_factory->create_istream_string( lv_xml ).
    li_parser = mi_ixml->create_parser( stream_factory = li_stream_factory
                                        istream        = li_istream
                                        document       = mi_xml_doc ).
    li_parser->add_strip_space_element( ).
    cl_abap_unit_assert=>assert_equals(
      act = li_parser->parse( )
      exp = 0 ).
    li_istream->close( ).

* fix()
    li_git ?= mi_xml_doc->find_from_name_ns( depth = 0
                                             name  = 'abapGit' ).
    li_abap = li_git->get_first_child( ).
    mi_xml_doc->get_root( )->remove_child( li_git ).
    mi_xml_doc->get_root( )->append_child( li_abap ).

* CALL TRANSFORMATION
    CALL TRANSFORMATION id
      OPTIONS value_handling = 'accept_data_loss'
      SOURCE XML mi_xml_doc
      RESULT data = ls_data.

    cl_abap_unit_assert=>assert_equals(
      act = ls_data-foo
      exp = 2 ).

* via dynamic table
    CLEAR ls_data.
    APPEND INITIAL LINE TO lt_rtab ASSIGNING <ls_rtab>.
    <ls_rtab>-name = 'DATA'.
    GET REFERENCE OF ls_data INTO <ls_rtab>-value.

    CALL TRANSFORMATION id
      OPTIONS value_handling = 'accept_data_loss'
      SOURCE XML mi_xml_doc
      RESULT (lt_rtab).

    cl_abap_unit_assert=>assert_equals(
      act = ls_data-foo
      exp = 2 ).
  ENDMETHOD.

  METHOD ref_to_xml.
    DATA result TYPE string.
    DATA ref    TYPE REF TO data.

    CALL TRANSFORMATION id
      SOURCE data = ref
      RESULT XML result.

    cl_abap_unit_assert=>assert_char_cp(
      act = result
      exp = '*<DATA/>*' ).
  ENDMETHOD.

  METHOD empty_object_to_xml.

    DATA lo     TYPE REF TO lcl_empty.
    DATA lv_xml TYPE string.

    CREATE OBJECT lo.

    CALL TRANSFORMATION id
      SOURCE data = lo
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_text_matches(
      pattern = |<DATA href="#o|
      text    = lv_xml ).

    cl_abap_unit_assert=>assert_text_matches(
      pattern = |<prg:LCL_EMPTY |
      text    = lv_xml ).

    cl_abap_unit_assert=>assert_text_matches(
      pattern = |<asx:heap |
      text    = lv_xml ).

  ENDMETHOD.

  METHOD attr_object_to_xml.

    DATA lo     TYPE REF TO lcl_attribute.
    DATA lv_xml TYPE string.

    CREATE OBJECT lo.

    CALL TRANSFORMATION id
       SOURCE data = lo
       RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_text_matches(
      pattern = |<DATA href="#o|
      text    = lv_xml ).

    cl_abap_unit_assert=>assert_text_matches(
      pattern = |<prg:LCL_ATTRIBUTE |
      text    = lv_xml ).

    cl_abap_unit_assert=>assert_text_matches(
      pattern = |<FOO>0</FOO>|
      text    = lv_xml ).

  ENDMETHOD.

  METHOD empty_obj_in_structure.

    DATA: BEGIN OF foo,
            bar TYPE REF TO cx_root,
          END OF foo.
    DATA lv_xml TYPE string.

    CALL TRANSFORMATION id
      SOURCE data = foo
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_text_matches(
      pattern = |<DATA><BAR/></DATA>|
      text    = lv_xml ).

  ENDMETHOD.

  METHOD obj_to_xml_to_obj.

    DATA lo     TYPE REF TO lcl_attribute.
    DATA lv_xml TYPE string.

    CREATE OBJECT lo.
    lo->foo = 5.

    CALL TRANSFORMATION id
       SOURCE data = lo
       RESULT XML lv_xml.

    CLEAR lo.

    CALL TRANSFORMATION id
       SOURCE XML lv_xml
       RESULT data = lo.

    cl_abap_unit_assert=>assert_not_initial( lo ).

    cl_abap_unit_assert=>assert_equals(
      act = lo->foo
      exp = 5 ).

  ENDMETHOD.

  METHOD obj_to_xml_to_obj_nested.

    DATA: BEGIN OF nested,
            foo TYPE i,
            lo  TYPE REF TO lcl_attribute,
          END OF nested.
    DATA lv_xml TYPE string.

    CREATE OBJECT nested-lo.
    nested-lo->foo = 5.

    CALL TRANSFORMATION id
      SOURCE data = nested
      RESULT XML lv_xml.

    CLEAR nested.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = nested.

    cl_abap_unit_assert=>assert_not_initial( nested-lo ).

    cl_abap_unit_assert=>assert_equals(
      act = nested-lo->foo
      exp = 5 ).

  ENDMETHOD.

  METHOD obj_to_xml_to_obj_intf.

    DATA: BEGIN OF nested,
            foo TYPE i,
            lo  TYPE REF TO lif_intf,
          END OF nested.
    DATA lv_xml TYPE string.
    DATA ref TYPE REF TO lcl_impl.

    CREATE OBJECT ref.
    ref->bar = 5.
    ref->lif_intf~id = 'moo'.
    nested-lo = ref.

    CALL TRANSFORMATION id
      SOURCE data = nested
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      exp = |*<LIF_INTF.ID>moo</LIF_INTF.ID>*|
      act = lv_xml ).

    CLEAR nested.
    CLEAR ref.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = nested.

    cl_abap_unit_assert=>assert_not_initial( nested-lo ).

    ref ?= nested-lo.

    cl_abap_unit_assert=>assert_equals(
      act = ref->bar
      exp = 5 ).

    cl_abap_unit_assert=>assert_equals(
      act = ref->lif_intf~id
      exp = 'moo' ).

  ENDMETHOD.

  METHOD obj_to_xml_to_obj_empty.

    DATA lv_xml TYPE string.
    DATA ref TYPE REF TO lcl_attribute.

    CALL TRANSFORMATION id
      SOURCE data = ref
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      exp = |*<DATA/>*|
      act = lv_xml ).

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = ref.

    cl_abap_unit_assert=>assert_initial( ref ).

  ENDMETHOD.

  METHOD structure_and_field.

    DATA: BEGIN OF nested,
            BEGIN OF empty,
              blah TYPE string,
            END OF empty,
            view TYPE string,
            BEGIN OF home,
              is_init TYPE abap_bool,
              btn_text TYPE string,
            END OF home,
            after1 TYPE string,
            after2 TYPE string,
          END OF nested.
    DATA lv_xml TYPE string.

    nested-view = 'hello'.
    nested-home-is_init = abap_true.
    nested-after1 = 'wor'.
    nested-after2 = 'ld'.

    CALL TRANSFORMATION id
      SOURCE data = nested
      RESULT XML lv_xml.

    CLEAR nested.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = nested.

    cl_abap_unit_assert=>assert_equals(
      act = nested-after2
      exp = 'ld' ).

  ENDMETHOD.

  METHOD obj_to_xml_multi.
    DATA lo     TYPE REF TO lcl_multi.
    DATA lv_xml TYPE string.

    CREATE OBJECT lo.
    lo->foo = 1.
    lo->bar = 2.

    CALL TRANSFORMATION id
      SOURCE data = lo
      RESULT XML lv_xml.

    CLEAR lo.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo.

    cl_abap_unit_assert=>assert_not_initial( lo ).

*    WRITE '@KERNEL console.dir(lo);'.

    cl_abap_unit_assert=>assert_equals(
      act = lo->foo
      exp = 1 ).

    cl_abap_unit_assert=>assert_equals(
      act = lo->bar
      exp = 2 ).
  ENDMETHOD.

  METHOD two_obj.

    DATA: BEGIN OF data,
            ref1 TYPE REF TO lcl_attribute,
            ref2 TYPE REF TO lcl_attribute,
          END OF data.
    DATA lv_xml TYPE string.

    CREATE OBJECT data-ref1.
    data-ref1->foo = 1.
    CREATE OBJECT data-ref2.
    data-ref2->foo = 2.

    CALL TRANSFORMATION id
      SOURCE data = data
      RESULT XML lv_xml.

    CLEAR data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = data.

    cl_abap_unit_assert=>assert_not_initial( data ).

    cl_abap_unit_assert=>assert_equals(
      exp = 1
      act = data-ref1->foo ).

    cl_abap_unit_assert=>assert_equals(
      exp = 2
      act = data-ref2->foo ).

  ENDMETHOD.

  METHOD nested_obj.

    DATA lo_nested TYPE REF TO lcl_nested.
    DATA lv_xml TYPE string.

    CREATE OBJECT lo_nested.
    lo_nested->moo = 5.
    CREATE OBJECT lo_nested->bar.
    lo_nested->bar->foo = 10.

    CALL TRANSFORMATION id
      SOURCE data = lo_nested
      RESULT XML lv_xml.

    CLEAR lo_nested.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo_nested.

    cl_abap_unit_assert=>assert_not_initial( lo_nested ).

    cl_abap_unit_assert=>assert_equals(
      exp = 5
      act = lo_nested->moo ).

    cl_abap_unit_assert=>assert_equals(
      exp = 10
      act = lo_nested->bar->foo ).

  ENDMETHOD.

  METHOD ref_table.

    DATA lo_obj TYPE REF TO lcl_ref_table.
    DATA lv_xml TYPE string.
    DATA lv_val TYPE i.

    CREATE OBJECT lo_obj.

    CREATE DATA lo_obj->attri.
    INSERT 123 INTO TABLE lo_obj->attri->*.

    CALL TRANSFORMATION id
      SOURCE data = lo_obj
      RESULT XML lv_xml
      OPTIONS data_refs = `heap-or-create`.

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<item>123</item>*' ).

    CLEAR lo_obj.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo_obj.

    cl_abap_unit_assert=>assert_not_initial( lo_obj ).

    READ TABLE lo_obj->attri->* INDEX 1 INTO lv_val.
    cl_abap_unit_assert=>assert_subrc( ).

    cl_abap_unit_assert=>assert_equals(
      exp = 123
      act = lv_val ).

  ENDMETHOD.

  METHOD empty_back_to_data.

    DATA lo_empty TYPE REF TO lcl_empty.
    DATA lv_xml   TYPE string.

    CREATE OBJECT lo_empty.

    CALL TRANSFORMATION id
      SOURCE data = lo_empty
      RESULT XML lv_xml.

    CLEAR lo_empty.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo_empty.

    cl_abap_unit_assert=>assert_bound( lo_empty ).

  ENDMETHOD.

  METHOD obj_with_table.

    DATA lo_table TYPE REF TO lcl_table.
    DATA lv_xml   TYPE string.
    DATA ls_row   LIKE LINE OF lo_table->itab.

    CREATE OBJECT lo_table.

    APPEND INITIAL LINE TO lo_table->itab.

    CALL TRANSFORMATION id
      SOURCE data = lo_table
      RESULT XML lv_xml.

    CLEAR lo_table.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo_table.

    cl_abap_unit_assert=>assert_not_initial( lo_table ).
    cl_abap_unit_assert=>assert_not_initial( lo_table->itab ).

    LOOP AT lo_table->itab INTO ls_row.
      cl_abap_unit_assert=>assert_initial( ls_row ).
    ENDLOOP.

  ENDMETHOD.

  METHOD obj_static_attr.
    DATA lv_xml TYPE string.
    DATA lo_ref TYPE REF TO lcl_static.

    CREATE OBJECT lo_ref.

    CALL TRANSFORMATION id
      SOURCE data = lo_ref
      RESULT XML lv_xml.

* static attributes are not serialized
    cl_abap_unit_assert=>assert_char_np(
      act = lv_xml
      exp = '*STATIC_FOO*' ).
  ENDMETHOD.

  METHOD dynamic_source.

    DATA lt_stab TYPE abap_trans_srcbind_tab.
    DATA lv_xml  TYPE string.

    FIELD-SYMBOLS <ls_stab> LIKE LINE OF lt_stab.

    APPEND INITIAL LINE TO lt_stab ASSIGNING <ls_stab>.
    <ls_stab>-name = 'HELLO'.
    GET REFERENCE OF 2 INTO <ls_stab>-value.

    CALL TRANSFORMATION id
      SOURCE (lt_stab)
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<HELLO>2</HELLO>*' ).

  ENDMETHOD.

  METHOD dynamic_source_ixml.

    DATA li_doc  TYPE REF TO if_ixml_document.
    DATA lt_stab TYPE abap_trans_srcbind_tab.
    DATA lv_xml  TYPE string.

    FIELD-SYMBOLS <ls_stab> LIKE LINE OF lt_stab.

    APPEND INITIAL LINE TO lt_stab ASSIGNING <ls_stab>.
    <ls_stab>-name = 'HELLO'.
    GET REFERENCE OF 3 INTO <ls_stab>-value.

    li_doc = cl_ixml=>create( )->create_document( ).

    CALL TRANSFORMATION id
      OPTIONS initial_components = 'suppress'
      SOURCE (lt_stab)
      RESULT XML li_doc.

    lv_xml = render_ixml( li_doc ).

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<HELLO>3</HELLO>*' ).

  ENDMETHOD.

  METHOD dynamic_source_ixml_structured.

    DATA li_doc  TYPE REF TO if_ixml_document.
    DATA lt_stab TYPE abap_trans_srcbind_tab.
    DATA lv_xml  TYPE string.
    DATA: BEGIN OF ls_struc,
            field TYPE i,
          END OF ls_struc.

    FIELD-SYMBOLS <ls_stab> LIKE LINE OF lt_stab.

    ls_struc-field = 4.

    APPEND INITIAL LINE TO lt_stab ASSIGNING <ls_stab>.
    <ls_stab>-name = 'HELLO'.
    GET REFERENCE OF ls_struc INTO <ls_stab>-value.

    li_doc = cl_ixml=>create( )->create_document( ).

    CALL TRANSFORMATION id
      OPTIONS initial_components = 'suppress'
      SOURCE (lt_stab)
      RESULT XML li_doc.

    lv_xml = render_ixml( li_doc ).

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<FIELD>4</FIELD>*' ).

  ENDMETHOD.

  METHOD dynamic_source_ixml_char.

    DATA li_doc  TYPE REF TO if_ixml_document.
    DATA lt_stab TYPE abap_trans_srcbind_tab.
    DATA lv_xml  TYPE string.
    DATA: BEGIN OF ls_struc,
            field TYPE c LENGTH 10,
          END OF ls_struc.

    FIELD-SYMBOLS <ls_stab> LIKE LINE OF lt_stab.

    ls_struc-field = 'foo'.

    APPEND INITIAL LINE TO lt_stab ASSIGNING <ls_stab>.
    <ls_stab>-name = 'HELLO'.
    GET REFERENCE OF ls_struc INTO <ls_stab>-value.

    li_doc = cl_ixml=>create( )->create_document( ).

    CALL TRANSFORMATION id
      OPTIONS initial_components = 'suppress'
      SOURCE (lt_stab)
      RESULT XML li_doc.

    lv_xml = render_ixml( li_doc ).

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<FIELD>foo</FIELD>*' ).

  ENDMETHOD.

  METHOD suppress1.

    DATA: BEGIN OF ls_foo,
            field TYPE i,
          END OF ls_foo.

    DATA lv_xml TYPE string.

    CALL TRANSFORMATION id
      OPTIONS initial_components = 'suppress'
      SOURCE foo = ls_foo
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<asx:values><FOO/></asx:values>*' ).

  ENDMETHOD.

  METHOD suppress2.

    DATA: BEGIN OF ls_foo,
            field1 TYPE i,
            field2 TYPE i,
          END OF ls_foo.

    DATA lv_xml TYPE string.

    ls_foo-field2 = 2.

    CALL TRANSFORMATION id
      OPTIONS initial_components = 'suppress'
      SOURCE foo = ls_foo
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<FOO><FIELD2>2</FIELD2></FOO>*' ).

  ENDMETHOD.

  METHOD suppress3.

    DATA lt_foo TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA lv_xml TYPE string.


    CALL TRANSFORMATION id
      OPTIONS initial_components = 'suppress'
      SOURCE foo = lt_foo
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<asx:values><FOO/></asx:values>*' ).

  ENDMETHOD.

  METHOD xml_to_xml.

    DATA lv_xml TYPE string.

    lv_xml = |<foo>2</foo>|.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT XML lv_xml.

* there might be a byte order mark,
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<foo>2</foo>*' ).

  ENDMETHOD.

  METHOD xml_to_xml_rm_header.

    DATA lv_xml TYPE string.
    DATA lv_bom TYPE xstring.

    lv_xml = |<?xml version="1.0" encoding="UTF-8" standalone="yes" ?><foo>2</foo>|.
    CALL TRANSFORMATION id SOURCE XML lv_xml RESULT XML lv_xml OPTIONS xml_header = 'no'.

    lv_bom = cl_abap_char_utilities=>byte_order_mark_little.
    REPLACE FIRST OCCURRENCE OF cl_abap_codepage=>convert_from(
      source   = lv_bom
      codepage = 'UTF-16' ) IN lv_xml WITH ''.

    cl_abap_unit_assert=>assert_equals(
      act = lv_xml
      exp = '<foo>2</foo>' ).

  ENDMETHOD.

  METHOD xml_to_xml_rm_header_bom.

    " DATA lv_xml     TYPE string.
    " DATA lv_str_bom TYPE string.
    " DATA lv_hex_bom TYPE xstring.

    " lv_xml = |<foo>2</foo>|.
    " CALL TRANSFORMATION id SOURCE XML lv_xml RESULT XML lv_xml OPTIONS xml_header = 'no'.

    " lv_hex_bom = cl_abap_char_utilities=>byte_order_mark_little.
    " lv_str_bom = cl_abap_codepage=>convert_from(
    "   source   = lv_hex_bom
    "   codepage = 'UTF-16' ).

    " lv_xml = lv_xml(1).

    " cl_abap_unit_assert=>assert_equals(
    "   act = lv_xml
    "   exp = lv_str_bom ).

  ENDMETHOD.

  METHOD byte_order_mark_big.

    DATA: BEGIN OF ls_data,
            foo TYPE i,
          END OF ls_data.
    DATA lv_xml     TYPE string.
    DATA lv_str_bom TYPE string.
    DATA lv_hex_bom TYPE xstring.

    lv_hex_bom = cl_abap_char_utilities=>byte_order_mark_big.
    lv_str_bom = cl_abap_codepage=>convert_from(
      source   = lv_hex_bom
      codepage = 'UTF-16' ).

    lv_xml = |{ lv_str_bom }<?xml version="1.0" encoding="utf-16"?>| &&
      |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0"><asx:values>| &&
      |<REPO></REPO>| &&
      |</asx:values></asx:abap>|.

    CALL TRANSFORMATION id
      OPTIONS value_handling = 'accept_data_loss'
      SOURCE XML lv_xml
      RESULT repo = ls_data.

  ENDMETHOD.

  METHOD byte_order_mark_little.

    DATA: BEGIN OF ls_data,
            foo TYPE i,
          END OF ls_data.
    DATA lv_xml     TYPE string.
    DATA lv_str_bom TYPE string.
    DATA lv_hex_bom TYPE xstring.

    lv_hex_bom = cl_abap_char_utilities=>byte_order_mark_little.
    lv_str_bom = cl_abap_codepage=>convert_from(
      source   = lv_hex_bom
      codepage = 'UTF-16' ).

    lv_xml = |{ lv_str_bom }<?xml version="1.0" encoding="utf-16"?>| &&
      |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0"><asx:values>| &&
      |<REPO></REPO>| &&
      |</asx:values></asx:abap>|.

    CALL TRANSFORMATION id
      OPTIONS value_handling = 'accept_data_loss'
      SOURCE XML lv_xml
      RESULT repo = ls_data.

  ENDMETHOD.

  METHOD xml_to_xml_sort_attributes1.

    DATA lv_xml TYPE string.

    lv_xml = |<c r="R2C1"><f t="shared" si="0" ref="A2:A4">A2</f></c>|.
    CALL TRANSFORMATION id SOURCE XML lv_xml RESULT XML lv_xml OPTIONS xml_header = 'no'.

    cl_abap_unit_assert=>assert_equals(
      act = lv_xml
      exp = |<c r="R2C1"><f ref="A2:A4" si="0" t="shared">A2</f></c>| ).

  ENDMETHOD.

  METHOD xml_to_xml_sort_attributes2.

    DATA lv_xml TYPE string.

    lv_xml = |<c r="R3C1"><f si="0" t="shared"/></c>|.
    CALL TRANSFORMATION id SOURCE XML lv_xml RESULT XML lv_xml OPTIONS xml_header = 'no'.

    cl_abap_unit_assert=>assert_equals(
      act = lv_xml
      exp = |<c r="R3C1"><f si="0" t="shared"/></c>| ).

  ENDMETHOD.

  METHOD dot_abapgit.

    DATA lv_xml TYPE string.
    DATA: BEGIN OF rs_data,
            starting_folder TYPE string,
          END OF rs_data.
    DATA lv_str_bom TYPE string.
    DATA lv_hex_bom TYPE xstring.

    lv_hex_bom = cl_abap_char_utilities=>byte_order_mark_big.
    lv_str_bom = cl_abap_codepage=>convert_from(
      source   = lv_hex_bom
      codepage = 'UTF-16' ).

    lv_xml = |{ lv_str_bom }<?xml version="1.0" encoding="utf-8"?>| &&
             |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">| &&
             | <asx:values>| &&
             |  <DATA>| &&
             |   <MASTER_LANGUAGE>E</MASTER_LANGUAGE>| &&
             |   <STARTING_FOLDER>/src/</STARTING_FOLDER>| &&
             |   <FOLDER_LOGIC>PREFIX</FOLDER_LOGIC>| &&
             |   <IGNORE>| &&
             |    <item>/LICENSE</item>| &&
             |    <item>/README.md</item>| &&
             |    <item>/abaplint.json</item>| &&
             |   </IGNORE>| &&
             |  </DATA>| &&
             | </asx:values>| &&
             |</asx:abap>|.

    CALL TRANSFORMATION id
      OPTIONS value_handling = 'accept_data_loss'
      SOURCE XML lv_xml
      RESULT data = rs_data.

    cl_abap_unit_assert=>assert_equals(
      act = rs_data-starting_folder
      exp = '/src/' ).

  ENDMETHOD.

  METHOD suppress_in_ixml_doc.
    " Reproduces: CALL TRANSFORMATION id OPTIONS initial_components = 'suppress'
    " with RESULT XML <if_ixml_document> does NOT suppress initial values.
    " LCL_OBJECT_TO_IXML ignores the option unlike LCL_DATA_TO_XML.

    TYPES: BEGIN OF ty_data,
             char_val TYPE c LENGTH 10,  " non-initial: 'HELLO'
             date_val TYPE d,            " initial: '00000000' -> must be suppressed
             numc_val TYPE n LENGTH 5,   " initial: '00000'    -> must be suppressed
           END OF ty_data.

    DATA ls_data   TYPE ty_data.
    DATA lt_stab   TYPE abap_trans_srcbind_tab.
    DATA ls_stab   TYPE abap_trans_srcbind.
    DATA li_ixml   TYPE REF TO if_ixml.
    DATA li_doc    TYPE REF TO if_ixml_document.
    DATA li_found  TYPE REF TO if_ixml_element.

    ls_data-char_val = 'HELLO'.

    GET REFERENCE OF ls_data INTO ls_stab-value.
    ls_stab-name = 'DATA'.
    INSERT ls_stab INTO TABLE lt_stab.

    li_ixml = cl_ixml=>create( ).
    li_doc  = li_ixml->create_document( ).

    CALL TRANSFORMATION id
      OPTIONS initial_components = 'suppress'
      SOURCE (lt_stab)
      RESULT XML li_doc.

    " Non-initial CHAR field must appear
    li_found = li_doc->find_from_name( 'CHAR_VAL' ).
    cl_abap_unit_assert=>assert_bound(
      act = li_found
      msg = 'CHAR_VAL (non-initial) must be in XML' ).

    " Initial DATS field must be suppressed
    li_found = li_doc->find_from_name( 'DATE_VAL' ).
    cl_abap_unit_assert=>assert_not_bound(
      act = li_found
      msg = 'DATE_VAL (initial 00000000) must be suppressed' ).

    " Initial NUMC field must be suppressed
    li_found = li_doc->find_from_name( 'NUMC_VAL' ).
    cl_abap_unit_assert=>assert_not_bound(
      act = li_found
      msg = 'NUMC_VAL (initial 00000) must be suppressed' ).

  ENDMETHOD.

  METHOD data_to_xstring.

    DATA: BEGIN OF ls_data,
            foo TYPE i,
          END OF ls_data.
    DATA lv_xml   TYPE xstring.
    DATA lv_start TYPE xstring.
    DATA lv_text  TYPE string.

    ls_data-foo = 2.

    CALL TRANSFORMATION id
      SOURCE data = ls_data
      RESULT XML lv_xml.

* the document starts with "<?xml", there is no byte order mark in front of it
    lv_start = lv_xml(5).
    cl_abap_unit_assert=>assert_equals(
      act = lv_start
      exp = '3C3F786D6C' ).

    lv_text = cl_abap_codepage=>convert_from( lv_xml ).
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_text
      exp = '<?xml version="1.0" encoding="utf-8"?>*<DATA><FOO>2</FOO></DATA>*' ).

  ENDMETHOD.

  METHOD xstring_to_data.

    DATA: BEGIN OF ls_data,
            foo TYPE i,
          END OF ls_data.
    DATA lv_xml TYPE xstring.

    lv_xml = cl_abap_codepage=>convert_to(
      |<?xml version="1.0" encoding="utf-8"?>| &&
      |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">| &&
      |<asx:values><DATA><FOO>2</FOO></DATA></asx:values></asx:abap>| ).

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = ls_data.

    cl_abap_unit_assert=>assert_equals(
      act = ls_data-foo
      exp = 2 ).

  ENDMETHOD.

  METHOD xstring_bom_to_data.

    DATA lv_data TYPE i.
    DATA lv_xml  TYPE xstring.

    lv_xml = cl_abap_codepage=>convert_to(
      |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">| &&
      |<asx:values><DATA>2</DATA></asx:values></asx:abap>| ).
    CONCATENATE cl_abap_char_utilities=>byte_order_mark_utf8 lv_xml INTO lv_xml IN BYTE MODE.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lv_data.

    cl_abap_unit_assert=>assert_equals(
      act = lv_data
      exp = 2 ).

  ENDMETHOD.

  METHOD xstring_json_to_data.

    DATA: BEGIN OF ls_message,
            field TYPE i,
          END OF ls_message.
    DATA lv_input TYPE xstring.

    lv_input = cl_abap_codepage=>convert_to( '{"DATA": {"FIELD": 321}}' ).

    CALL TRANSFORMATION id SOURCE XML lv_input RESULT data = ls_message.

    cl_abap_unit_assert=>assert_equals(
      act = ls_message-field
      exp = 321 ).

  ENDMETHOD.

  METHOD xstring_roundtrip_utf8.

    DATA lv_euro TYPE xstring.
    DATA lv_text TYPE string.
    DATA lv_copy TYPE string.
    DATA lv_xml  TYPE xstring.

* the euro sign takes three bytes in UTF-8
    lv_euro = 'E282AC'.
    lv_text = cl_abap_codepage=>convert_from( lv_euro ).

    CALL TRANSFORMATION id
      SOURCE data = lv_text
      RESULT XML lv_xml.

    FIND lv_euro IN lv_xml IN BYTE MODE.
    cl_abap_unit_assert=>assert_subrc( ).

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lv_copy.

    cl_abap_unit_assert=>assert_equals(
      act = lv_copy
      exp = lv_text ).

  ENDMETHOD.

  METHOD obj_to_xstring_to_obj.

    DATA lo     TYPE REF TO lcl_attribute.
    DATA lv_xml TYPE xstring.

    CREATE OBJECT lo.
    lo->foo = 5.

    CALL TRANSFORMATION id
      SOURCE data = lo
      RESULT XML lv_xml.

    CLEAR lo.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo.

    cl_abap_unit_assert=>assert_not_initial( lo ).

    cl_abap_unit_assert=>assert_equals(
      act = lo->foo
      exp = 5 ).

  ENDMETHOD.

  METHOD ref_unnamed_table_raises.
* a table type declared with the variable has only a technical name

    DATA lt_unnamed  TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lr_data     TYPE REF TO data.
    DATA lv_xml      TYPE string.
    DATA lx_error    TYPE REF TO cx_xslt_serialization_error.
    DATA lx_previous TYPE REF TO cx_reference_not_serializable.

    CREATE DATA lr_data LIKE lt_unnamed.

    TRY.
        CALL TRANSFORMATION id
          SOURCE data = lr_data
          RESULT XML lv_xml.
        cl_abap_unit_assert=>fail( ).
      CATCH cx_xslt_serialization_error INTO lx_error.
        lx_previous ?= lx_error->previous.
        cl_abap_unit_assert=>assert_bound( lx_previous ).
    ENDTRY.

  ENDMETHOD.

  METHOD ref_unnamed_struc_raises.

    DATA: BEGIN OF ls_unnamed,
            foo TYPE i,
          END OF ls_unnamed.
    DATA lr_data TYPE REF TO data.
    DATA lv_xml  TYPE string.

    CREATE DATA lr_data LIKE ls_unnamed.

    TRY.
        CALL TRANSFORMATION id
          SOURCE data = lr_data
          RESULT XML lv_xml.
        cl_abap_unit_assert=>fail( ).
      CATCH cx_xslt_serialization_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD ref_unnamed_in_obj_raises.

    DATA lt_unnamed TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lo_obj     TYPE REF TO lcl_ref_data.
    DATA lv_xml     TYPE string.

    CREATE OBJECT lo_obj.
    CREATE DATA lo_obj->attri LIKE lt_unnamed.

    TRY.
        CALL TRANSFORMATION id
          SOURCE data = lo_obj
          RESULT XML lv_xml.
        cl_abap_unit_assert=>fail( ).
      CATCH cx_xslt_serialization_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD not_serializable_raises.

    DATA lo     TYPE REF TO lcl_not_serializable.
    DATA lv_xml TYPE string.

    CREATE OBJECT lo.

    TRY.
        CALL TRANSFORMATION id
          SOURCE data = lo
          RESULT XML lv_xml.
        cl_abap_unit_assert=>fail( ).
      CATCH cx_xslt_serialization_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD not_serializable_in_struc.

    DATA: BEGIN OF ls_state,
            ref TYPE REF TO object,
          END OF ls_state.
    DATA lv_xml TYPE string.

    CREATE OBJECT ls_state-ref TYPE lcl_not_serializable.

    TRY.
        CALL TRANSFORMATION id
          SOURCE data = ls_state
          RESULT XML lv_xml.
        cl_abap_unit_assert=>fail( ).
      CATCH cx_xslt_serialization_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD not_serializable_attribute.

    DATA lo     TYPE REF TO lcl_holds_not_serializable.
    DATA lv_xml TYPE string.

    CREATE OBJECT lo.
    CREATE OBJECT lo->ref.

    TRY.
        CALL TRANSFORMATION id
          SOURCE data = lo
          RESULT XML lv_xml.
        cl_abap_unit_assert=>fail( ).
      CATCH cx_xslt_serialization_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD not_serializable_from_xml.
* an object element without internalName, as earlier versions wrote it, is read back as an initial reference

    DATA lo     TYPE REF TO lcl_not_serializable.
    DATA lv_xml TYPE string.

    lv_xml = |<?xml version="1.0" encoding="utf-16"?>| &&
      |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">| &&
      |<asx:values><DATA href="#o1"/></asx:values>| &&
      |<asx:heap xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:abap="http://www.sap.com/abapxml/types/built-in"| &&
      | xmlns:cls="http://www.sap.com/abapxml/classes/global" xmlns:dic="http://www.sap.com/abapxml/types/dictionary">| &&
      |<prg:LCL_NOT_SERIALIZABLE xmlns:prg="http://www.sap.com/abapxml/classes/class-pool/TODO" id="o1"/>| &&
      |</asx:heap></asx:abap>|.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo.

    cl_abap_unit_assert=>assert_initial( lo ).

  ENDMETHOD.

  METHOD ref_unnamed_ignored.

    DATA lt_unnamed TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lr_data    TYPE REF TO data.
    DATA lv_xml     TYPE string.

    CREATE DATA lr_data LIKE lt_unnamed.

    CALL TRANSFORMATION id
      OPTIONS technical_types = 'ignore'
      SOURCE data = lr_data
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_np(
      act = lv_xml
      exp = '*href*' ).

  ENDMETHOD.

  METHOD ref_unnamed_in_obj_ignored.
* the option also reaches a reference that is an attribute of an object in the heap

    DATA lt_unnamed TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lo_obj     TYPE REF TO lcl_ref_data.
    DATA lv_xml     TYPE string.

    CREATE OBJECT lo_obj.
    CREATE DATA lo_obj->attri LIKE lt_unnamed.

    CALL TRANSFORMATION id
      OPTIONS technical_types = 'ignore'
      SOURCE data = lo_obj
      RESULT XML lv_xml.

    CLEAR lo_obj.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo_obj.

    cl_abap_unit_assert=>assert_not_initial( lo_obj ).
    cl_abap_unit_assert=>assert_initial( lo_obj->attri ).

  ENDMETHOD.

  METHOD ref_unnamed_elementary.
* an elementary type needs no name of its own

    DATA lv_unnamed TYPE c LENGTH 10.
    DATA lr_data    TYPE REF TO data.
    DATA lv_xml     TYPE string.

    FIELD-SYMBOLS <lv_data> TYPE any.

    CREATE DATA lr_data LIKE lv_unnamed.
    ASSIGN lr_data->* TO <lv_data>.
    <lv_data> = 'hello'.

    CALL TRANSFORMATION id
      SOURCE data = lr_data
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*hello*' ).

  ENDMETHOD.

  METHOD options_reset_per_call.

    DATA: BEGIN OF ls_data,
            foo TYPE i,
          END OF ls_data.
    DATA lv_xml TYPE string.

    CALL TRANSFORMATION id
      OPTIONS initial_components = 'suppress'
      SOURCE data = ls_data
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_np(
      act = lv_xml
      exp = '*<FOO>*' ).

    CALL TRANSFORMATION id
      SOURCE data = ls_data
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<FOO>0</FOO>*' ).

  ENDMETHOD.

  METHOD obj_cycle.

    DATA lo_first  TYPE REF TO lcl_linked.
    DATA lo_second TYPE REF TO lcl_linked.
    DATA lv_xml    TYPE string.
    DATA lv_count  TYPE i.

    CREATE OBJECT lo_first.
    lo_first->foo = 1.
    CREATE OBJECT lo_second.
    lo_second->foo = 2.
    lo_first->other = lo_second.
    lo_second->other = lo_first.

    CALL TRANSFORMATION id
      SOURCE data = lo_first
      RESULT XML lv_xml.

    FIND ALL OCCURRENCES OF ' id="o' IN lv_xml MATCH COUNT lv_count.
    cl_abap_unit_assert=>assert_equals(
      exp = 2
      act = lv_count ).

    CLEAR lo_first.
    CLEAR lo_second.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo_first.

    lo_second = lo_first->other.
    cl_abap_unit_assert=>assert_equals(
      exp = 1
      act = lo_first->foo ).
    cl_abap_unit_assert=>assert_equals(
      exp = 2
      act = lo_second->foo ).
    cl_abap_unit_assert=>assert_true( boolc( lo_second->other = lo_first ) ).
    cl_abap_unit_assert=>assert_true( boolc( lo_second <> lo_first ) ).

  ENDMETHOD.

  METHOD obj_self_reference.

    DATA lo_obj TYPE REF TO lcl_linked.
    DATA lv_xml TYPE string.

    CREATE OBJECT lo_obj.
    lo_obj->foo = 3.
    lo_obj->other = lo_obj.

    CALL TRANSFORMATION id
      SOURCE data = lo_obj
      RESULT XML lv_xml.

    CLEAR lo_obj.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo_obj.

    cl_abap_unit_assert=>assert_equals(
      exp = 3
      act = lo_obj->foo ).
    cl_abap_unit_assert=>assert_true( boolc( lo_obj->other = lo_obj ) ).

  ENDMETHOD.

  METHOD obj_referenced_twice.

    DATA: BEGIN OF data,
            ref1 TYPE REF TO lcl_attribute,
            ref2 TYPE REF TO lcl_attribute,
          END OF data.
    DATA lv_xml   TYPE string.
    DATA lv_count TYPE i.

    CREATE OBJECT data-ref1.
    data-ref1->foo = 1.
    data-ref2 = data-ref1.

    CALL TRANSFORMATION id
      SOURCE data = data
      RESULT XML lv_xml.

    FIND ALL OCCURRENCES OF ' id="o' IN lv_xml MATCH COUNT lv_count.
    cl_abap_unit_assert=>assert_equals(
      exp = 1
      act = lv_count ).

    CLEAR data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = data.

    cl_abap_unit_assert=>assert_true( boolc( data-ref1 = data-ref2 ) ).
    data-ref1->foo = 5.
    cl_abap_unit_assert=>assert_equals(
      exp = 5
      act = data-ref2->foo ).

  ENDMETHOD.

  METHOD data_ref_referenced_twice.

    DATA: BEGIN OF data,
            ref1 TYPE REF TO i,
            ref2 TYPE REF TO i,
          END OF data.
    DATA lv_xml   TYPE string.
    DATA lv_count TYPE i.

    CREATE DATA data-ref1.
    data-ref1->* = 7.
    data-ref2 = data-ref1.

    CALL TRANSFORMATION id
      SOURCE data = data
      RESULT XML lv_xml.

    FIND ALL OCCURRENCES OF ' id="d' IN lv_xml MATCH COUNT lv_count.
    cl_abap_unit_assert=>assert_equals(
      exp = 1
      act = lv_count ).

    CLEAR data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = data.

    cl_abap_unit_assert=>assert_equals(
      exp = 7
      act = data-ref2->* ).
    data-ref1->* = 8.
    cl_abap_unit_assert=>assert_equals(
      exp = 8
      act = data-ref2->* ).

  ENDMETHOD.

  METHOD obj_twice_new_per_call.

    DATA lo_obj    TYPE REF TO lcl_attribute.
    DATA lo_first  TYPE REF TO lcl_attribute.
    DATA lo_second TYPE REF TO lcl_attribute.
    DATA lv_xml    TYPE string.

    CREATE OBJECT lo_obj.
    lo_obj->foo = 4.

    CALL TRANSFORMATION id
      SOURCE data = lo_obj
      RESULT XML lv_xml.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo_first.
    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lo_second.

    cl_abap_unit_assert=>assert_true( boolc( lo_first <> lo_second ) ).
    cl_abap_unit_assert=>assert_equals(
      exp = 4
      act = lo_second->foo ).

  ENDMETHOD.

  METHOD data_ref_in_structure.
* the referenced table comes back with its type, a table type of this class

    DATA ls_root TYPE ty_root.
    DATA ls_back TYPE ty_root.
    DATA lt_line TYPE ty_lines.
    DATA ls_line TYPE ty_line.
    DATA lv_xml  TYPE string.

    FIELD-SYMBOLS <lt_table> TYPE STANDARD TABLE.

    ls_line-name = 'A'.
    APPEND ls_line TO lt_line.
    ls_line-name = 'B'.
    APPEND ls_line TO lt_line.
    CREATE DATA ls_root-top TYPE ty_lines.
    ASSIGN ls_root-top->* TO <lt_table>.
    <lt_table> = lt_line.

    CALL TRANSFORMATION id
      SOURCE root = ls_root
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<prg:LTCL_CALL_TRANSFORMATION.TY_LINES id="d1" xmlns:prg="http://www.sap.com/abapxml/types/class-pool/KERNEL_CALL_TRANSFORMATION">*' ).

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT root = ls_back.

    ASSIGN ls_back-top->* TO <lt_table>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = <lt_table>
      exp = lt_line ).

  ENDMETHOD.

  METHOD data_ref_in_table_line.
* a dictionary table type, referenced from the lines of a table

    DATA lt_roots TYPE ty_roots.
    DATA lt_back  TYPE ty_roots.
    DATA ls_root  TYPE ty_root.
    DATA lv_xml   TYPE string.

    FIELD-SYMBOLS <lt_table> TYPE string_table.
    FIELD-SYMBOLS <lt_any>   TYPE STANDARD TABLE.

    CREATE DATA ls_root-top TYPE string_table.
    ASSIGN ls_root-top->* TO <lt_table>.
    APPEND `hello` TO <lt_table>.
    APPEND `world` TO <lt_table>.
    APPEND ls_root TO lt_roots.

    CALL TRANSFORMATION id
      SOURCE data = lt_roots
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<dic:STRING_TABLE id="d1">*' ).

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lt_back.

    READ TABLE lt_back INDEX 1 INTO ls_root.
    cl_abap_unit_assert=>assert_subrc( ).
    ASSIGN ls_root-top->* TO <lt_any>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( <lt_any> )
      exp = 2 ).
    cl_abap_unit_assert=>assert_equals(
      act = cl_abap_typedescr=>describe_by_data_ref( ls_root-top )->absolute_name
      exp = '\TYPE=STRING_TABLE' ).

  ENDMETHOD.

  METHOD data_ref_ddic_structure.
* a data reference at the top, to a dictionary structure

    DATA lr_data TYPE REF TO data.
    DATA lv_xml  TYPE string.

    FIELD-SYMBOLS <ls_msg> TYPE symsg.

    CREATE DATA lr_data TYPE symsg.
    ASSIGN lr_data->* TO <ls_msg>.
    <ls_msg>-msgid = 'ZZ'.
    <ls_msg>-msgno = '001'.

    CALL TRANSFORMATION id
      SOURCE data = lr_data
      RESULT XML lv_xml.

    CLEAR lr_data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lr_data.

    ASSIGN lr_data->* TO <ls_msg>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = <ls_msg>-msgid
      exp = 'ZZ' ).
    cl_abap_unit_assert=>assert_equals(
      act = <ls_msg>-msgno
      exp = '001' ).

  ENDMETHOD.

  METHOD data_ref_elementary.
* built-in types, named as in the table of asXML for elementary types

    TYPES: BEGIN OF ty_refs,
             int    TYPE REF TO data,
             char   TYPE REF TO data,
             packed TYPE REF TO data,
             str    TYPE REF TO data,
           END OF ty_refs.
    TYPES ty_p TYPE p LENGTH 8 DECIMALS 2.
    DATA ls_refs TYPE ty_refs.
    DATA lv_xml  TYPE string.
    DATA lo_type TYPE REF TO cl_abap_typedescr.

    FIELD-SYMBOLS <lv_any> TYPE any.

    CREATE DATA ls_refs-int TYPE i.
    ASSIGN ls_refs-int->* TO <lv_any>.
    <lv_any> = 42.
    CREATE DATA ls_refs-char TYPE c LENGTH 10.
    ASSIGN ls_refs-char->* TO <lv_any>.
    <lv_any> = 'hello'.
    CREATE DATA ls_refs-packed TYPE ty_p.
    ASSIGN ls_refs-packed->* TO <lv_any>.
    <lv_any> = '12.34'.
    CREATE DATA ls_refs-str TYPE string.
    ASSIGN ls_refs-str->* TO <lv_any>.
    <lv_any> = `text`.

    CALL TRANSFORMATION id
      SOURCE data = ls_refs
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<xsd:int id="d1">*<abap:string id="d2" maxLength="10">*<abap:decimal id="d3" totalDigits="15" fractionDigits="2">*<xsd:string id="d4">*' ).

    CLEAR ls_refs.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = ls_refs.

    lo_type = cl_abap_typedescr=>describe_by_data_ref( ls_refs-int ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->type_kind
      exp = cl_abap_typedescr=>typekind_int ).
    ASSIGN ls_refs-int->* TO <lv_any>.
    cl_abap_unit_assert=>assert_equals(
      act = <lv_any>
      exp = 42 ).

    lo_type = cl_abap_typedescr=>describe_by_data_ref( ls_refs-char ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->type_kind
      exp = cl_abap_typedescr=>typekind_char ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->length
      exp = 20 ).

    lo_type = cl_abap_typedescr=>describe_by_data_ref( ls_refs-packed ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->type_kind
      exp = cl_abap_typedescr=>typekind_packed ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->length
      exp = 8 ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->decimals
      exp = 2 ).
    ASSIGN ls_refs-packed->* TO <lv_any>.
    cl_abap_unit_assert=>assert_equals(
      act = <lv_any>
      exp = '12.34' ).

    lo_type = cl_abap_typedescr=>describe_by_data_ref( ls_refs-str ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_type->type_kind
      exp = cl_abap_typedescr=>typekind_string ).

  ENDMETHOD.

  METHOD data_ref_global_class_type.
* a type of a global class

    DATA lr_data TYPE REF TO data.
    DATA lv_xml  TYPE string.

    FIELD-SYMBOLS <ls_options> TYPE kernel_call_transformation=>ty_options.

    CREATE DATA lr_data TYPE kernel_call_transformation=>ty_options.
    ASSIGN lr_data->* TO <ls_options>.
    <ls_options>-xml_header = `no`.

    CALL TRANSFORMATION id
      SOURCE data = lr_data
      RESULT XML lv_xml.

    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '*<prg:KERNEL_CALL_TRANSFORMATION.TY_OPTIONS id="d1" xmlns:prg="http://www.sap.com/abapxml/types/class-pool/KERNEL_CALL_TRANSFORMATION">*' ).

    CLEAR lr_data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lr_data.

    ASSIGN lr_data->* TO <ls_options>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = <ls_options>-xml_header
      exp = `no` ).

  ENDMETHOD.

  METHOD obj_any_heap_key.
* the key of a heap element is set by the runtime on serialization, any key can
* be used on deserialization - here one that does not start with o

    DATA: BEGIN OF data,
            ref1 TYPE REF TO lcl_attribute,
            ref2 TYPE REF TO lcl_attribute,
          END OF data.
    DATA lv_xml TYPE string.

    CREATE OBJECT data-ref1.
    data-ref1->foo = 5.
    data-ref2 = data-ref1.

    CALL TRANSFORMATION id
      SOURCE data = data
      RESULT XML lv_xml.

    REPLACE ALL OCCURRENCES OF `href="#o1"` IN lv_xml WITH `href="#key29"`.
    REPLACE ALL OCCURRENCES OF ` id="o1"` IN lv_xml WITH ` id="key29"`.
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '* id="key29"*' ).

    CLEAR data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = data.

    cl_abap_unit_assert=>assert_bound( data-ref1 ).
    cl_abap_unit_assert=>assert_equals(
      exp = 5
      act = data-ref1->foo ).
    cl_abap_unit_assert=>assert_true( boolc( data-ref1 = data-ref2 ) ).

  ENDMETHOD.

  METHOD data_ref_any_heap_key.
* a data reference whose heap element has a key that starts with o

    DATA lr_data TYPE REF TO i.
    DATA lv_xml  TYPE string.

    CREATE DATA lr_data.
    lr_data->* = 42.

    CALL TRANSFORMATION id
      SOURCE dref = lr_data
      RESULT XML lv_xml.

    REPLACE ALL OCCURRENCES OF `href="#d1"` IN lv_xml WITH `href="#o7"`.
    REPLACE ALL OCCURRENCES OF ` id="d1"` IN lv_xml WITH ` id="o7"`.
    cl_abap_unit_assert=>assert_char_cp(
      act = lv_xml
      exp = '* id="o7"*' ).

    CLEAR lr_data.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT dref = lr_data.

    cl_abap_unit_assert=>assert_bound( lr_data ).
    cl_abap_unit_assert=>assert_equals(
      exp = 42
      act = lr_data->* ).

  ENDMETHOD.

  METHOD empty_table_clears_strings.

    DATA lt_empty TYPE string_table.
    DATA lt_full  TYPE string_table.
    DATA lv_xml   TYPE string.

    CALL TRANSFORMATION id
      SOURCE data = lt_empty
      RESULT XML lv_xml.

    INSERT `a` INTO TABLE lt_full.
    INSERT `b` INTO TABLE lt_full.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lt_full.

    cl_abap_unit_assert=>assert_initial( lt_full ).

  ENDMETHOD.

  METHOD empty_table_clears_structs.

    TYPES: BEGIN OF ty_row,
             num TYPE i,
             str TYPE string,
           END OF ty_row.
    DATA lt_empty TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA lt_full  TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
    DATA ls_row   TYPE ty_row.
    DATA lv_xml   TYPE string.

    CALL TRANSFORMATION id
      SOURCE data = lt_empty
      RESULT XML lv_xml.

    ls_row-num = 1.
    ls_row-str = `a`.
    INSERT ls_row INTO TABLE lt_full.
    ls_row-num = 2.
    ls_row-str = `b`.
    INSERT ls_row INTO TABLE lt_full.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lt_full.

    cl_abap_unit_assert=>assert_initial( lt_full ).

  ENDMETHOD.

  METHOD self_closing_table_clears.

    DATA lt_full TYPE string_table.
    DATA lv_xml  TYPE string.

    lv_xml = |<?xml version="1.0" encoding="utf-16"?>| &&
      |<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">| &&
      |<asx:values><DATA/></asx:values></asx:abap>|.

    INSERT `a` INTO TABLE lt_full.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lt_full.

    cl_abap_unit_assert=>assert_initial( lt_full ).

  ENDMETHOD.

  METHOD table_rows_replace_target.

    DATA lt_source TYPE string_table.
    DATA lt_full   TYPE string_table.
    DATA lv_xml    TYPE string.

    INSERT `x` INTO TABLE lt_source.
    INSERT `y` INTO TABLE lt_source.

    CALL TRANSFORMATION id
      SOURCE data = lt_source
      RESULT XML lv_xml.

    INSERT `a` INTO TABLE lt_full.
    INSERT `b` INTO TABLE lt_full.
    INSERT `c` INTO TABLE lt_full.

    CALL TRANSFORMATION id
      SOURCE XML lv_xml
      RESULT data = lt_full.

    cl_abap_unit_assert=>assert_equals(
      exp = lt_source
      act = lt_full ).

  ENDMETHOD.

ENDCLASS.
