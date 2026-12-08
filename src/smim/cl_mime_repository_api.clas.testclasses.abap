CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
* all database access goes to doubles, the real tables are never touched
    CLASS-DATA gi_environment TYPE REF TO if_osql_test_environment.
    DATA mi_api TYPE REF TO if_mr_api.

    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS put_get FOR TESTING.
    METHODS put_overwrite FOR TESTING.
    METHODS get_not_found FOR TESTING.
    METHODS get_folder FOR TESTING.
    METHODS put_into_folder FOR TESTING.
    METHODS folder_exists FOR TESTING.
    METHODS file_list FOR TESTING.
    METHODS file_list_recursive FOR TESTING.
    METHODS file_list_not_folder FOR TESTING.
    METHODS io_url_roundtrip FOR TESTING.
    METHODS get_by_io FOR TESTING.
    METHODS new_loio FOR TESTING.
    METHODS new_loio_exists FOR TESTING.
    METHODS properties FOR TESTING.
    METHODS delete_file FOR TESTING.
    METHODS delete_not_found FOR TESTING.
    METHODS delete_children FOR TESTING.
    METHODS case_insensitive FOR TESTING.
    METHODS language FOR TESTING.
    METHODS prefix FOR TESTING.
    METHODS parameter_missing FOR TESTING.
    METHODS smim_tables FOR TESTING.

    METHODS put
      IMPORTING iv_url     TYPE string
                iv_content TYPE xstring DEFAULT '41424344'.
    METHODS create_folder
      IMPORTING iv_url TYPE string.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD class_setup.
    DATA lt_tables TYPE if_osql_test_environment=>ty_t_sobjnames.

    APPEND 'KERNEL_SMIM_URL' TO lt_tables.
    APPEND 'KERNEL_SMIM_CONT' TO lt_tables.
    APPEND 'SMIMLOIO' TO lt_tables.
    APPEND 'SMIMLOIOT' TO lt_tables.
    APPEND 'SMIMPHIO' TO lt_tables.
    APPEND 'SMIMPHF' TO lt_tables.
    gi_environment = cl_osql_test_environment=>create( lt_tables ).
  ENDMETHOD.

  METHOD class_teardown.
    gi_environment->destroy( ).
  ENDMETHOD.

  METHOD setup.
    gi_environment->clear_doubles( ).
    mi_api = cl_mime_repository_api=>get_api( ).
  ENDMETHOD.

  METHOD put.
    mi_api->put(
      EXPORTING
        i_url     = iv_url
        i_content = iv_content
      EXCEPTIONS
        OTHERS    = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
  ENDMETHOD.

  METHOD create_folder.
    mi_api->create_folder(
      EXPORTING
        i_url  = iv_url
      EXCEPTIONS
        OTHERS = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
  ENDMETHOD.

  METHOD put_get.
    DATA lv_content   TYPE xstring.
    DATA lv_mime_type TYPE string.
    DATA lv_folder    TYPE abap_bool.
    DATA ls_loio      TYPE skwf_io.
    DATA lv_changed   TYPE smimphio-chng_time.

    put( '/SAP/PUBLIC/test.txt' ).

    mi_api->get(
      EXPORTING
        i_url                  = '/SAP/PUBLIC/test.txt'
      IMPORTING
        e_is_folder            = lv_folder
        e_content              = lv_content
        e_mime_type            = lv_mime_type
        e_loio                 = ls_loio
        e_content_last_changed = lv_changed
      EXCEPTIONS
        OTHERS                 = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_content
      exp = '41424344' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_mime_type
      exp = 'text/plain' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_folder
      exp = abap_false ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_loio-objtype
      exp = 'L' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_loio-class
      exp = 'M_TEXT_L' ).
    cl_abap_unit_assert=>assert_equals(
      act = strlen( ls_loio-objid )
      exp = 32 ).
    cl_abap_unit_assert=>assert_not_initial( lv_changed ).
  ENDMETHOD.

  METHOD put_overwrite.
    DATA lv_content TYPE xstring.

    put( '/SAP/PUBLIC/test.txt' ).
    put( iv_url     = '/SAP/PUBLIC/test.txt'
         iv_content = '4546' ).

    mi_api->get(
      EXPORTING
        i_url     = '/SAP/PUBLIC/test.txt'
      IMPORTING
        e_content = lv_content
      EXCEPTIONS
        OTHERS    = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_content
      exp = '4546' ).
  ENDMETHOD.

  METHOD get_not_found.
    mi_api->get(
      EXPORTING
        i_url     = '/SAP/PUBLIC/nothing.txt'
      EXCEPTIONS
        not_found = 1
        OTHERS    = 2 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
  ENDMETHOD.

  METHOD get_folder.
    DATA lv_folder TYPE abap_bool.
    DATA ls_loio   TYPE skwf_io.

    create_folder( '/SAP/PUBLIC/folder' ).

    mi_api->get(
      EXPORTING
        i_url       = '/SAP/PUBLIC/folder'
      IMPORTING
        e_is_folder = lv_folder
        e_loio      = ls_loio
      EXCEPTIONS
        OTHERS      = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_folder
      exp = abap_true ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_loio-objtype
      exp = 'F' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_loio-class
      exp = 'M_FOLDER' ).
  ENDMETHOD.

  METHOD put_into_folder.
    create_folder( '/SAP/PUBLIC/folder' ).

    mi_api->put(
      EXPORTING
        i_url     = '/SAP/PUBLIC/folder/'
        i_content = '41'
      EXCEPTIONS
        is_folder = 1
        OTHERS    = 2 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
  ENDMETHOD.

  METHOD folder_exists.
    create_folder( '/SAP/PUBLIC/folder' ).

    mi_api->create_folder(
      EXPORTING
        i_url         = '/SAP/PUBLIC/folder'
      EXCEPTIONS
        folder_exists = 1
        OTHERS        = 2 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
  ENDMETHOD.

  METHOD file_list.
    DATA lt_files TYPE string_table.
    DATA lt_exp   TYPE string_table.

    create_folder( '/SAP/PUBLIC/folder' ).
    create_folder( '/SAP/PUBLIC/folder/sub' ).
    put( '/SAP/PUBLIC/folder/b.txt' ).
    put( '/SAP/PUBLIC/folder/a.txt' ).
    put( '/SAP/PUBLIC/folder/sub/c.txt' ).
    put( '/SAP/PUBLIC/folder_other.txt' ).
    put( '/SAP/PUBLIC/folderxa.txt' ).

    mi_api->file_list(
      EXPORTING
        i_url   = '/SAP/PUBLIC/folder'
      IMPORTING
        e_files = lt_files
      EXCEPTIONS
        OTHERS  = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    APPEND '/SAP/PUBLIC/folder/a.txt' TO lt_exp.
    APPEND '/SAP/PUBLIC/folder/b.txt' TO lt_exp.
    APPEND '/SAP/PUBLIC/folder/sub' TO lt_exp.
    cl_abap_unit_assert=>assert_equals(
      act = lt_files
      exp = lt_exp ).
  ENDMETHOD.

  METHOD file_list_recursive.
    DATA lt_files TYPE string_table.
    DATA lt_exp   TYPE string_table.

    create_folder( '/SAP/PUBLIC/folder' ).
    create_folder( '/SAP/PUBLIC/folder/sub' ).
    put( '/SAP/PUBLIC/folder/a.txt' ).
    put( '/SAP/PUBLIC/folder/sub/c.txt' ).

    mi_api->file_list(
      EXPORTING
        i_url            = '/SAP/PUBLIC/folder'
        i_recursive_call = abap_true
      IMPORTING
        e_files          = lt_files
      EXCEPTIONS
        OTHERS           = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    APPEND '/SAP/PUBLIC/folder/a.txt' TO lt_exp.
    APPEND '/SAP/PUBLIC/folder/sub' TO lt_exp.
    APPEND '/SAP/PUBLIC/folder/sub/c.txt' TO lt_exp.
    cl_abap_unit_assert=>assert_equals(
      act = lt_files
      exp = lt_exp ).
  ENDMETHOD.

  METHOD file_list_not_folder.
    put( '/SAP/PUBLIC/test.txt' ).

    mi_api->file_list(
      EXPORTING
        i_url         = '/SAP/PUBLIC/test.txt'
      EXCEPTIONS
        is_not_folder = 1
        OTHERS        = 2 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
  ENDMETHOD.

  METHOD io_url_roundtrip.
    DATA ls_loio   TYPE skwf_io.
    DATA lv_url    TYPE string.
    DATA lv_folder TYPE abap_bool.

    put( '/SAP/PUBLIC/test.txt' ).

    mi_api->get_io_for_url(
      EXPORTING
        i_url  = '/SAP/PUBLIC/test.txt'
      IMPORTING
        e_loio = ls_loio
      EXCEPTIONS
        OTHERS = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    mi_api->get_url_for_io(
      EXPORTING
        i_loio      = ls_loio-objid
      IMPORTING
        e_url       = lv_url
        e_is_folder = lv_folder
      EXCEPTIONS
        OTHERS      = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_url
      exp = '/SAP/PUBLIC/test.txt' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_folder
      exp = abap_false ).

    mi_api->get_url_for_io(
      EXPORTING
        i_loio    = 'nothing'
      EXCEPTIONS
        not_found = 1
        OTHERS    = 2 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
  ENDMETHOD.

  METHOD get_by_io.
    DATA ls_loio    TYPE skwf_io.
    DATA lv_content TYPE xstring.
    DATA lv_phio_id TYPE sdok_docid.

    put( '/SAP/PUBLIC/test.png' ).

    mi_api->get_io_for_url(
      EXPORTING
        i_url  = '/SAP/PUBLIC/test.png'
      IMPORTING
        e_loio = ls_loio
      EXCEPTIONS
        OTHERS = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_loio-class
      exp = 'M_IMAGE_L' ).

    mi_api->get_by_io(
      EXPORTING
        i_loio    = ls_loio-objid
      IMPORTING
        e_content = lv_content
        e_phio_id = lv_phio_id
      EXCEPTIONS
        OTHERS    = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_content
      exp = '41424344' ).
    cl_abap_unit_assert=>assert_not_initial( lv_phio_id ).
  ENDMETHOD.

  METHOD new_loio.
* like abapGit deserializing, the LOIO comes from the repository
    DATA ls_new  TYPE skwf_io.
    DATA ls_loio TYPE skwf_io.

    ls_new-objtype = 'F'.
    ls_new-class = 'M_FOLDER'.
    ls_new-objid = '0050569ac5931edba68607caa2e000aa'.
    mi_api->create_folder(
      EXPORTING
        i_url         = '/SAP/PUBLIC/zgit'
        i_folder_loio = ls_new
      EXCEPTIONS
        OTHERS        = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    ls_new-objtype = 'L'.
    ls_new-class = 'M_APP_L'.
    ls_new-objid = '0050569ac5931edba68607caa2e000da'.
    mi_api->put(
      EXPORTING
        i_url      = '/SAP/PUBLIC/zgit/merge-worker.js'
        i_content  = '41'
        i_new_loio = ls_new
      EXCEPTIONS
        OTHERS     = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    mi_api->get_io_for_url(
      EXPORTING
        i_url  = '/SAP/PUBLIC/zgit/merge-worker.js'
      IMPORTING
        e_loio = ls_loio
      EXCEPTIONS
        OTHERS = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_loio
      exp = ls_new ).
  ENDMETHOD.

  METHOD new_loio_exists.
    DATA ls_new TYPE skwf_io.

    ls_new-objid = '0050569ac5931edba68607caa2e000da'.
    mi_api->put(
      EXPORTING
        i_url      = '/SAP/PUBLIC/a.txt'
        i_content  = '41'
        i_new_loio = ls_new
      EXCEPTIONS
        OTHERS     = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    mi_api->put(
      EXPORTING
        i_url                   = '/SAP/PUBLIC/b.txt'
        i_content               = '41'
        i_new_loio              = ls_new
      EXCEPTIONS
        new_loio_already_exists = 1
        OTHERS                  = 2 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
  ENDMETHOD.

  METHOD properties.
    DATA lv_folder    TYPE abap_bool.
    DATA lv_mime_type TYPE string.
    DATA lv_name      TYPE string.
    DATA lv_size      TYPE i.
    DATA lv_bin_data  TYPE abap_bool.
    DATA ls_phio      TYPE skwf_io.
    DATA lv_language  TYPE langu.

    put( iv_url     = '/SAP/PUBLIC/logo.png'
         iv_content = '0102030405' ).

    mi_api->properties(
      EXPORTING
        i_url       = '/SAP/PUBLIC/logo.png'
      IMPORTING
        e_is_folder = lv_folder
        e_mime_type = lv_mime_type
        e_name      = lv_name
        e_size      = lv_size
        e_bin_data  = lv_bin_data
        e_phio      = ls_phio
        e_language  = lv_language
      EXCEPTIONS
        OTHERS      = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_folder
      exp = abap_false ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_mime_type
      exp = 'image/png' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_name
      exp = 'logo.png' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_size
      exp = 5 ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_bin_data
      exp = abap_true ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_phio-objtype
      exp = 'P' ).
    cl_abap_unit_assert=>assert_equals(
      act = ls_phio-class
      exp = 'M_IMAGE_P' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_language
      exp = sy-langu ).
  ENDMETHOD.

  METHOD delete_file.
    put( '/SAP/PUBLIC/test.txt' ).

    mi_api->delete(
      EXPORTING
        i_url  = '/SAP/PUBLIC/test.txt'
      EXCEPTIONS
        OTHERS = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    mi_api->get(
      EXPORTING
        i_url     = '/SAP/PUBLIC/test.txt'
      EXCEPTIONS
        not_found = 1
        OTHERS    = 2 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
  ENDMETHOD.

  METHOD delete_not_found.
    mi_api->delete(
      EXPORTING
        i_url     = '/SAP/PUBLIC/test.txt'
      EXCEPTIONS
        not_found = 1
        OTHERS    = 2 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
  ENDMETHOD.

  METHOD delete_children.
    create_folder( '/SAP/PUBLIC/folder' ).
    create_folder( '/SAP/PUBLIC/folder/sub' ).
    put( '/SAP/PUBLIC/folder/sub/c.txt' ).
    put( '/SAP/PUBLIC/folder2.txt' ).

    mi_api->delete(
      EXPORTING
        i_url         = '/SAP/PUBLIC/folder'
      EXCEPTIONS
        error_occured = 1
        OTHERS        = 2 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).

    mi_api->delete(
      EXPORTING
        i_url             = '/SAP/PUBLIC/folder'
        i_delete_children = abap_true
      EXCEPTIONS
        OTHERS            = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    mi_api->get(
      EXPORTING
        i_url     = '/SAP/PUBLIC/folder/sub/c.txt'
      EXCEPTIONS
        not_found = 1
        OTHERS    = 2 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).

    mi_api->get(
      EXPORTING
        i_url  = '/SAP/PUBLIC/folder2.txt'
      EXCEPTIONS
        OTHERS = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
  ENDMETHOD.

  METHOD case_insensitive.
    DATA lv_content TYPE xstring.

    put( '/SAP/PUBLIC/Test.txt' ).

    mi_api->get(
      EXPORTING
        i_url     = '/sap/public/TEST.TXT'
      IMPORTING
        e_content = lv_content
      EXCEPTIONS
        OTHERS    = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_content
      exp = '41424344' ).
  ENDMETHOD.

  METHOD language.
    DATA lv_content  TYPE xstring.
    DATA lv_language TYPE langu.

    mi_api->put(
      EXPORTING
        i_url      = '/SAP/PUBLIC/test.txt'
        i_content  = '4445'
        i_language = 'D'
      EXCEPTIONS
        OTHERS     = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    mi_api->put(
      EXPORTING
        i_url      = '/SAP/PUBLIC/test.txt'
        i_content  = '454E'
        i_language = 'E'
      EXCEPTIONS
        OTHERS     = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    lv_language = 'D'.
    mi_api->get(
      EXPORTING
        i_url      = '/SAP/PUBLIC/test.txt'
      IMPORTING
        e_content  = lv_content
      CHANGING
        c_language = lv_language
      EXCEPTIONS
        OTHERS     = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_content
      exp = '4445' ).

* a language without content falls back to the original language
    lv_language = 'F'.
    mi_api->get(
      EXPORTING
        i_url      = '/SAP/PUBLIC/test.txt'
      IMPORTING
        e_content  = lv_content
      CHANGING
        c_language = lv_language
      EXCEPTIONS
        OTHERS     = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_content
      exp = '4445' ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_language
      exp = 'D' ).
  ENDMETHOD.

  METHOD prefix.
    DATA li_api     TYPE REF TO if_mr_api.
    DATA lv_content TYPE xstring.

    li_api = cl_mime_repository_api=>get_api( '/SAP/BC/BSP/SAP/zapp' ).
    li_api->put(
      EXPORTING
        i_url     = 'index.html'
        i_content = '41'
      EXCEPTIONS
        OTHERS    = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    mi_api->get(
      EXPORTING
        i_url     = '/SAP/BC/BSP/SAP/zapp/index.html'
      IMPORTING
        e_content = lv_content
      EXCEPTIONS
        OTHERS    = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_content
      exp = '41' ).
  ENDMETHOD.

  METHOD parameter_missing.
    mi_api->get(
      EXPORTING
        i_url             = ''
      EXCEPTIONS
        parameter_missing = 1
        OTHERS            = 2 ).
    cl_abap_unit_assert=>assert_subrc( exp = 1 ).
  ENDMETHOD.

  METHOD smim_tables.
* abapGit reads SMIMLOIO and SMIMPHF directly
    DATA ls_loio     TYPE skwf_io.
    DATA lv_user     TYPE smimloio-chng_user.
    DATA lt_filename TYPE STANDARD TABLE OF smimphf-file_name WITH DEFAULT KEY.
    DATA lt_exp      TYPE STANDARD TABLE OF smimphf-file_name WITH DEFAULT KEY.

    put( '/SAP/PUBLIC/test.txt' ).
    mi_api->get_io_for_url(
      EXPORTING
        i_url  = '/SAP/PUBLIC/test.txt'
      IMPORTING
        e_loio = ls_loio
      EXCEPTIONS
        OTHERS = 1 ).
    cl_abap_unit_assert=>assert_subrc( ).

    SELECT SINGLE chng_user FROM smimloio WHERE loio_id = @ls_loio-objid INTO @lv_user.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_user
      exp = sy-uname ).

    SELECT file_name FROM smimphf WHERE langu = @sy-langu AND loio_id = @ls_loio-objid
      ORDER BY PRIMARY KEY
      INTO TABLE @lt_filename.
    APPEND 'test.txt' TO lt_exp.
    cl_abap_unit_assert=>assert_equals(
      act = lt_filename
      exp = lt_exp ).
  ENDMETHOD.

ENDCLASS.
