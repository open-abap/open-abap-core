CLASS cl_mime_repository_api DEFINITION PUBLIC FINAL CREATE PRIVATE.

  PUBLIC SECTION.
    INTERFACES if_mr_api.
    ALIASES get_api FOR if_mr_api~get_api.

  PRIVATE SECTION.
* SMIMLOIO, SMIMLOIOT, SMIMPHIO and SMIMPHF are kept like on SAP, so callers
* selecting from them directly (eg. abapGit) work. The URL of each object and
* the file contents are kept in the open-abap tables KERNEL_SMIM_URL and KERNEL_SMIM_CONT
    TYPES ty_entries TYPE STANDARD TABLE OF kernel_smim_url WITH DEFAULT KEY.

    CONSTANTS c_folder_class TYPE sdok_class VALUE 'M_FOLDER'.
    CONSTANTS c_objtype_folder TYPE skwf_ioty VALUE 'F'.
    CONSTANTS c_objtype_loio TYPE skwf_ioty VALUE 'L'.
    CONSTANTS c_objtype_phio TYPE skwf_ioty VALUE 'P'.
    CONSTANTS c_file_num TYPE smimphf-file_num VALUE '0000000001'.

    DATA mv_prefix TYPE string.

    METHODS normalize_url
      IMPORTING iv_url        TYPE csequence
      RETURNING VALUE(rv_url) TYPE string.
    METHODS find_by_url
      IMPORTING iv_url          TYPE string
      RETURNING VALUE(rs_entry) TYPE kernel_smim_url.
    METHODS find_by_loio
      IMPORTING iv_loio         TYPE sdok_docid
      RETURNING VALUE(rs_entry) TYPE kernel_smim_url.
    METHODS find_children
      IMPORTING iv_url            TYPE string
                iv_recursive      TYPE abap_bool
      RETURNING VALUE(rt_entries) TYPE ty_entries.
    METHODS find_phio
      IMPORTING iv_loio        TYPE sdok_docid
                iv_language    TYPE langu
      RETURNING VALUE(rs_phio) TYPE smimphio.
    METHODS to_io
      IMPORTING is_entry     TYPE kernel_smim_url
      RETURNING VALUE(rs_io) TYPE skwf_io.
    METHODS remove
      IMPORTING iv_loio TYPE sdok_docid.
    CLASS-METHODS file_name
      IMPORTING iv_url         TYPE string
      RETURNING VALUE(rv_name) TYPE string.
    CLASS-METHODS mime_type
      IMPORTING iv_url              TYPE string
      RETURNING VALUE(rv_mime_type) TYPE string.
    CLASS-METHODS default_class
      IMPORTING iv_mime_type    TYPE string
      RETURNING VALUE(rv_class) TYPE sdok_class.
    CLASS-METHODS phio_class
      IMPORTING iv_lo_class     TYPE sdok_class
      RETURNING VALUE(rv_class) TYPE sdok_class.
    CLASS-METHODS timestamp
      RETURNING VALUE(rv_timestamp) TYPE smimphio-chng_time.
    CLASS-METHODS new_id
      RETURNING VALUE(rv_id) TYPE sdok_docid
      RAISING   cx_uuid_error.
ENDCLASS.

CLASS cl_mime_repository_api IMPLEMENTATION.

  METHOD if_mr_api~get_api.
    DATA lo_api TYPE REF TO cl_mime_repository_api.
    CREATE OBJECT lo_api.
    lo_api->mv_prefix = i_prefix.
    IF lo_api->mv_prefix IS NOT INITIAL
        AND lo_api->mv_prefix NP '*/'.
      lo_api->mv_prefix = lo_api->mv_prefix && '/'.
    ENDIF.
    r_mr_api = lo_api.
  ENDMETHOD.

  METHOD if_mr_api~get.
    DATA ls_entry    TYPE kernel_smim_url.
    DATA ls_phio     TYPE smimphio.
    DATA lv_language TYPE langu.
    DATA lv_mimetype TYPE smimphf-mimetype.

    CLEAR e_is_folder.
    CLEAR e_content.
    CLEAR e_mime_type.
    CLEAR e_loio.
    CLEAR e_content_last_changed.

    IF i_url IS INITIAL.
      RAISE parameter_missing.
    ENDIF.

    ls_entry = find_by_url( normalize_url( i_url ) ).
    IF ls_entry IS INITIAL.
      RAISE not_found.
    ENDIF.

    e_loio = to_io( ls_entry ).
    IF ls_entry-folder = abap_true.
      e_is_folder = abap_true.
      RETURN.
    ENDIF.

    lv_language = sy-langu.
    IF c_language IS SUPPLIED AND c_language IS NOT INITIAL.
      lv_language = c_language.
    ENDIF.
    ls_phio = find_phio( iv_loio     = ls_entry-loio_id
                         iv_language = lv_language ).
    IF ls_phio IS INITIAL.
      RAISE not_found.
    ENDIF.

    SELECT SINGLE content FROM kernel_smim_cont
      WHERE langu = @ls_phio-langu AND loio_id = @ls_phio-loio_id AND phio_id = @ls_phio-phio_id
      INTO @e_content.
    SELECT SINGLE mimetype FROM smimphf
      WHERE langu = @ls_phio-langu AND loio_id = @ls_phio-loio_id AND phio_id = @ls_phio-phio_id
      AND file_num = @c_file_num
      INTO @lv_mimetype.
    e_mime_type = lv_mimetype.
    e_content_last_changed = ls_phio-chng_time.
    IF c_language IS SUPPLIED.
      c_language = ls_phio-langu.
    ENDIF.
  ENDMETHOD.

  METHOD if_mr_api~get_by_io.
    DATA ls_entry    TYPE kernel_smim_url.
    DATA lv_language TYPE langu.

    CLEAR e_is_folder.
    CLEAR e_content.
    CLEAR e_content_last_changed.
    CLEAR e_mime_type.
    CLEAR e_phio_id.

    IF i_loio IS INITIAL.
      RAISE parameter_missing.
    ENDIF.

    ls_entry = find_by_loio( i_loio ).
    IF ls_entry IS INITIAL.
      RAISE not_found.
    ENDIF.

    IF c_language IS SUPPLIED.
      lv_language = c_language.
    ENDIF.
    if_mr_api~get(
      EXPORTING
        i_url                  = ls_entry-url
      IMPORTING
        e_is_folder            = e_is_folder
        e_content              = e_content
        e_mime_type            = e_mime_type
        e_content_last_changed = e_content_last_changed
      CHANGING
        c_language             = lv_language
      EXCEPTIONS
        not_found              = 1
        OTHERS                 = 2 ).
    IF sy-subrc = 1.
      RAISE not_found.
    ELSEIF sy-subrc <> 0.
      RAISE error_occured.
    ENDIF.

    IF e_is_folder = abap_false.
      e_phio_id = find_phio( iv_loio     = ls_entry-loio_id
                             iv_language = lv_language )-phio_id.
    ENDIF.
    IF c_language IS SUPPLIED.
      c_language = lv_language.
    ENDIF.
  ENDMETHOD.

  METHOD if_mr_api~get_url_for_io.
    DATA ls_entry TYPE kernel_smim_url.

    CLEAR e_url.
    CLEAR e_is_folder.

    IF i_loio IS INITIAL.
      RAISE parameter_missing.
    ENDIF.

    ls_entry = find_by_loio( i_loio ).
    IF ls_entry IS INITIAL.
      RAISE not_found.
    ENDIF.

    e_url = ls_entry-url.
    e_is_folder = ls_entry-folder.
  ENDMETHOD.

  METHOD if_mr_api~get_io_for_url.
    DATA ls_entry TYPE kernel_smim_url.

    CLEAR e_is_folder.
    CLEAR e_loio.

    IF i_url IS INITIAL.
      RAISE parameter_missing.
    ENDIF.

    ls_entry = find_by_url( normalize_url( i_url ) ).
    IF ls_entry IS INITIAL.
      RAISE not_found.
    ENDIF.

    e_is_folder = ls_entry-folder.
    e_loio = to_io( ls_entry ).
  ENDMETHOD.

  METHOD if_mr_api~create_folder.
    DATA lv_url    TYPE string.
    DATA ls_entry  TYPE kernel_smim_url.
    DATA ls_exists TYPE kernel_smim_url.
    DATA ls_loio   TYPE smimloio.
    DATA ls_loiot  TYPE smimloiot.
    DATA lv_now    TYPE smimloio-chng_time.

    CLEAR e_folder_io.

    IF i_url IS INITIAL.
      RAISE parameter_missing.
    ENDIF.

    lv_url = normalize_url( i_url ).
    ls_exists = find_by_url( lv_url ).
    IF ls_exists IS NOT INITIAL.
      RAISE folder_exists.
    ENDIF.

    IF i_folder_loio-objid IS NOT INITIAL.
      ls_exists = find_by_loio( i_folder_loio-objid ).
      IF ls_exists IS NOT INITIAL.
        RAISE error_occured.
      ENDIF.
      ls_entry-loio_id = i_folder_loio-objid.
    ELSE.
      TRY.
          ls_entry-loio_id = new_id( ).
        CATCH cx_uuid_error.
          RAISE error_occured.
      ENDTRY.
    ENDIF.
    ls_entry-folder = abap_true.
    ls_entry-url = lv_url.
    ls_entry-url_lower = to_lower( lv_url ).
    INSERT kernel_smim_url FROM @ls_entry.

    lv_now = timestamp( ).
    ls_loio-loio_id = ls_entry-loio_id.
    ls_loio-lo_class = c_folder_class.
    ls_loio-master_lg = i_language.
    ls_loio-crea_user = sy-uname.
    ls_loio-crea_time = lv_now.
    ls_loio-chng_user = sy-uname.
    ls_loio-chng_time = lv_now.
    INSERT smimloio FROM @ls_loio.

    IF i_description IS NOT INITIAL.
      ls_loiot-langu = i_language.
      ls_loiot-loio_id = ls_entry-loio_id.
      ls_loiot-lo_class = c_folder_class.
      ls_loiot-descript = i_description.
      INSERT smimloiot FROM @ls_loiot.
    ENDIF.

    e_folder_io = to_io( ls_entry ).
  ENDMETHOD.

  METHOD if_mr_api~put.
    DATA lv_url       TYPE string.
    DATA ls_entry     TYPE kernel_smim_url.
    DATA ls_exists    TYPE kernel_smim_url.
    DATA ls_loio      TYPE smimloio.
    DATA ls_loiot     TYPE smimloiot.
    DATA lt_phio      TYPE STANDARD TABLE OF smimphio WITH DEFAULT KEY.
    DATA ls_phio      TYPE smimphio.
    DATA ls_phf       TYPE smimphf.
    DATA ls_cont      TYPE kernel_smim_cont.
    DATA lv_language  TYPE langu.
    DATA lv_mime_type TYPE string.
    DATA lv_now       TYPE smimphio-chng_time.

    IF i_url IS INITIAL.
      RAISE parameter_missing.
    ENDIF.

    lv_url = normalize_url( i_url ).
    lv_language = i_language.
    IF lv_language IS INITIAL.
      lv_language = sy-langu.
    ENDIF.
    lv_mime_type = mime_type( lv_url ).
    lv_now = timestamp( ).

    ls_entry = find_by_url( lv_url ).
    IF ls_entry-folder = abap_true.
      RAISE is_folder.
    ENDIF.

    IF ls_entry IS INITIAL.
      IF i_new_loio-objid IS NOT INITIAL.
        ls_exists = find_by_loio( i_new_loio-objid ).
        IF ls_exists IS NOT INITIAL.
          RAISE new_loio_already_exists.
        ENDIF.
        ls_entry-loio_id = i_new_loio-objid.
      ELSE.
        TRY.
            ls_entry-loio_id = new_id( ).
          CATCH cx_uuid_error.
            RAISE error_occured.
        ENDTRY.
      ENDIF.
      ls_entry-url = lv_url.
      ls_entry-url_lower = to_lower( lv_url ).
      INSERT kernel_smim_url FROM @ls_entry.

      ls_loio-loio_id = ls_entry-loio_id.
      ls_loio-lo_class = i_new_loio-class.
      IF ls_loio-lo_class IS INITIAL.
        ls_loio-lo_class = default_class( lv_mime_type ).
      ENDIF.
      ls_loio-master_lg = lv_language.
      ls_loio-crea_user = sy-uname.
      ls_loio-crea_time = lv_now.
    ELSE.
      SELECT SINGLE * FROM smimloio WHERE loio_id = @ls_entry-loio_id INTO @ls_loio.
    ENDIF.
    ls_loio-chng_user = sy-uname.
    ls_loio-chng_time = lv_now.
    MODIFY smimloio FROM @ls_loio.

    IF i_description IS NOT INITIAL.
      ls_loiot-langu = lv_language.
      ls_loiot-loio_id = ls_loio-loio_id.
      ls_loiot-lo_class = ls_loio-lo_class.
      ls_loiot-descript = i_description.
      MODIFY smimloiot FROM @ls_loiot.
    ENDIF.

* one physical document per language, overwritten by each put
    SELECT * FROM smimphio
      WHERE langu = @lv_language AND loio_id = @ls_loio-loio_id
      ORDER BY PRIMARY KEY
      INTO TABLE @lt_phio.
    READ TABLE lt_phio INDEX 1 INTO ls_phio.
    IF sy-subrc <> 0.
      ls_phio-langu = lv_language.
      ls_phio-loio_id = ls_loio-loio_id.
      TRY.
          ls_phio-phio_id = new_id( ).
        CATCH cx_uuid_error.
          RAISE error_occured.
      ENDTRY.
      ls_phio-crea_user = sy-uname.
      ls_phio-crea_time = lv_now.
    ENDIF.
    ls_phio-lo_class = ls_loio-lo_class.
    ls_phio-ph_class = phio_class( ls_loio-lo_class ).
    IF i_description IS NOT INITIAL.
      ls_phio-descript = i_description.
    ENDIF.
    ls_phio-chng_user = sy-uname.
    ls_phio-chng_time = lv_now.
    MODIFY smimphio FROM @ls_phio.

    ls_phf-langu = ls_phio-langu.
    ls_phf-loio_id = ls_phio-loio_id.
    ls_phf-phio_id = ls_phio-phio_id.
    ls_phf-file_num = c_file_num.
    ls_phf-ph_class = ls_phio-ph_class.
    ls_phf-mimetype = lv_mime_type.
    ls_phf-file_size = xstrlen( i_content ).
    ls_phf-file_name = file_name( lv_url ).
    MODIFY smimphf FROM @ls_phf.

    ls_cont-langu = ls_phio-langu.
    ls_cont-loio_id = ls_phio-loio_id.
    ls_cont-phio_id = ls_phio-phio_id.
    ls_cont-content = i_content.
    MODIFY kernel_smim_cont FROM @ls_cont.
  ENDMETHOD.

  METHOD if_mr_api~delete.
    DATA lv_url      TYPE string.
    DATA ls_entry    TYPE kernel_smim_url.
    DATA lt_children TYPE ty_entries.
    DATA ls_child    TYPE kernel_smim_url.

    IF i_url IS INITIAL.
      RAISE parameter_missing.
    ENDIF.

    lv_url = normalize_url( i_url ).
    ls_entry = find_by_url( lv_url ).
    IF ls_entry IS INITIAL.
      RAISE not_found.
    ENDIF.

    IF ls_entry-folder = abap_true.
      lt_children = find_children( iv_url       = lv_url
                                   iv_recursive = abap_true ).
      IF lt_children IS NOT INITIAL AND i_delete_children = abap_false.
        RAISE error_occured.
      ENDIF.
      LOOP AT lt_children INTO ls_child.
        remove( ls_child-loio_id ).
      ENDLOOP.
    ENDIF.

    remove( ls_entry-loio_id ).
  ENDMETHOD.

  METHOD if_mr_api~file_list.
    DATA lv_url     TYPE string.
    DATA ls_entry   TYPE kernel_smim_url.
    DATA lt_entries TYPE ty_entries.

    CLEAR e_files.

    IF i_url IS INITIAL.
      RAISE parameter_missing.
    ENDIF.

    lv_url = normalize_url( i_url ).
    ls_entry = find_by_url( lv_url ).
    IF ls_entry IS INITIAL.
      RAISE not_found.
    ELSEIF ls_entry-folder = abap_false.
      RAISE is_not_folder.
    ENDIF.

    lt_entries = find_children( iv_url       = ls_entry-url
                                iv_recursive = i_recursive_call ).
    LOOP AT lt_entries INTO ls_entry.
      APPEND ls_entry-url TO e_files.
    ENDLOOP.
  ENDMETHOD.

  METHOD if_mr_api~properties.
    DATA ls_entry TYPE kernel_smim_url.
    DATA ls_phio  TYPE smimphio.
    DATA ls_phf   TYPE smimphf.

    CLEAR e_is_folder.
    CLEAR e_mime_type.
    CLEAR e_name.
    CLEAR e_size.
    CLEAR e_bin_data.
    CLEAR e_loio.
    CLEAR e_phio.
    CLEAR e_language.
    CLEAR e_phio_last_changed.

    IF i_url IS INITIAL.
      RAISE parameter_missing.
    ENDIF.

    ls_entry = find_by_url( normalize_url( i_url ) ).
    IF ls_entry IS INITIAL.
      RAISE not_found.
    ENDIF.

    e_loio = to_io( ls_entry ).
    e_name = file_name( ls_entry-url ).
    IF ls_entry-folder = abap_true.
      e_is_folder = abap_true.
      RETURN.
    ENDIF.

    ls_phio = find_phio( iv_loio     = ls_entry-loio_id
                         iv_language = sy-langu ).
    IF ls_phio IS INITIAL.
      RAISE error_occured.
    ENDIF.
    SELECT SINGLE * FROM smimphf
      WHERE langu = @ls_phio-langu AND loio_id = @ls_phio-loio_id AND phio_id = @ls_phio-phio_id
      AND file_num = @c_file_num
      INTO @ls_phf.

    e_phio-objtype = c_objtype_phio.
    e_phio-class = ls_phio-ph_class.
    e_phio-objid = ls_phio-phio_id.
    e_language = ls_phio-langu.
    e_phio_last_changed = ls_phio-chng_time.
    e_mime_type = ls_phf-mimetype.
    e_size = ls_phf-file_size.
    e_bin_data = xsdbool( ls_phf-mimetype NP 'text/*' ).
  ENDMETHOD.

  METHOD normalize_url.
    DATA lv_length TYPE i.

    rv_url = iv_url.
    IF mv_prefix IS NOT INITIAL AND rv_url IS NOT INITIAL AND rv_url(1) <> '/'.
      rv_url = mv_prefix && rv_url.
    ENDIF.
    WHILE strlen( rv_url ) > 1 AND rv_url CP '*/'.
      lv_length = strlen( rv_url ) - 1.
      rv_url = rv_url(lv_length).
    ENDWHILE.
  ENDMETHOD.

  METHOD find_by_url.
* the repository is case insensitive
    DATA lt_entries TYPE ty_entries.
    DATA lv_lower   TYPE string.

    lv_lower = to_lower( iv_url ).
    SELECT * FROM kernel_smim_url
      WHERE url_lower = @lv_lower
      ORDER BY PRIMARY KEY
      INTO TABLE @lt_entries.
    READ TABLE lt_entries INDEX 1 INTO rs_entry.
  ENDMETHOD.

  METHOD find_by_loio.
    SELECT SINGLE * FROM kernel_smim_url WHERE loio_id = @iv_loio INTO @rs_entry.
  ENDMETHOD.

  METHOD find_children.
    DATA lt_all     TYPE ty_entries.
    DATA ls_entry   TYPE kernel_smim_url.
    DATA lv_prefix  TYPE string.
    DATA lv_pattern TYPE string.
    DATA lv_length  TYPE i.
    DATA lv_rest    TYPE string.

    lv_prefix = to_lower( iv_url ) && '/'.
    lv_length = strlen( lv_prefix ).
    lv_pattern = lv_prefix && '%'.

* LIKE also matches "_" and "%" in the URL as wildcards, the loop keeps the real children
    SELECT * FROM kernel_smim_url
      WHERE url_lower LIKE @lv_pattern
      ORDER BY PRIMARY KEY
      INTO TABLE @lt_all.

    LOOP AT lt_all INTO ls_entry.
      IF strlen( ls_entry-url_lower ) <= lv_length
          OR ls_entry-url_lower(lv_length) <> lv_prefix.
        CONTINUE.
      ENDIF.
      lv_rest = ls_entry-url_lower+lv_length.
      IF iv_recursive = abap_false AND lv_rest CA '/'.
        CONTINUE.
      ENDIF.
      APPEND ls_entry TO rt_entries.
    ENDLOOP.

    SORT rt_entries BY url_lower ASCENDING.
  ENDMETHOD.

  METHOD find_phio.
* the requested language, else the original language, else any language
    DATA lt_phio      TYPE STANDARD TABLE OF smimphio WITH DEFAULT KEY.
    DATA lv_master_lg TYPE smimloio-master_lg.

    SELECT * FROM smimphio
      WHERE loio_id = @iv_loio
      ORDER BY PRIMARY KEY
      INTO TABLE @lt_phio.

    READ TABLE lt_phio INTO rs_phio WITH KEY langu = iv_language.
    IF sy-subrc = 0.
      RETURN.
    ENDIF.

    SELECT SINGLE master_lg FROM smimloio WHERE loio_id = @iv_loio INTO @lv_master_lg.
    READ TABLE lt_phio INTO rs_phio WITH KEY langu = lv_master_lg.
    IF sy-subrc = 0.
      RETURN.
    ENDIF.

    READ TABLE lt_phio INTO rs_phio INDEX 1.
  ENDMETHOD.

  METHOD to_io.
    IF is_entry-folder = abap_true.
      rs_io-objtype = c_objtype_folder.
    ELSE.
      rs_io-objtype = c_objtype_loio.
    ENDIF.
    rs_io-objid = is_entry-loio_id.
    SELECT SINGLE lo_class FROM smimloio WHERE loio_id = @is_entry-loio_id INTO @rs_io-class.
  ENDMETHOD.

  METHOD remove.
    DELETE FROM kernel_smim_url WHERE loio_id = @iv_loio.
    DELETE FROM kernel_smim_cont WHERE loio_id = @iv_loio.
    DELETE FROM smimloio WHERE loio_id = @iv_loio.
    DELETE FROM smimloiot WHERE loio_id = @iv_loio.
    DELETE FROM smimphio WHERE loio_id = @iv_loio.
    DELETE FROM smimphf WHERE loio_id = @iv_loio.
  ENDMETHOD.

  METHOD file_name.
    DATA lt_parts TYPE string_table.
    SPLIT iv_url AT '/' INTO TABLE lt_parts.
    READ TABLE lt_parts INDEX lines( lt_parts ) INTO rv_name.
  ENDMETHOD.

  METHOD mime_type.
    DATA lt_parts     TYPE string_table.
    DATA lv_extension TYPE string.

    SPLIT to_lower( file_name( iv_url ) ) AT '.' INTO TABLE lt_parts.
    IF lines( lt_parts ) > 1.
      READ TABLE lt_parts INDEX lines( lt_parts ) INTO lv_extension.
    ENDIF.

    CASE lv_extension.
      WHEN 'htm' OR 'html'.
        rv_mime_type = 'text/html'.
      WHEN 'css'.
        rv_mime_type = 'text/css'.
      WHEN 'js' OR 'mjs'.
        rv_mime_type = 'text/javascript'.
      WHEN 'txt'.
        rv_mime_type = 'text/plain'.
      WHEN 'csv'.
        rv_mime_type = 'text/csv'.
      WHEN 'xml' OR 'xsl' OR 'xslt'.
        rv_mime_type = 'text/xml'.
      WHEN 'json'.
        rv_mime_type = 'application/json'.
      WHEN 'pdf'.
        rv_mime_type = 'application/pdf'.
      WHEN 'zip'.
        rv_mime_type = 'application/zip'.
      WHEN 'png'.
        rv_mime_type = 'image/png'.
      WHEN 'gif'.
        rv_mime_type = 'image/gif'.
      WHEN 'jpg' OR 'jpeg'.
        rv_mime_type = 'image/jpeg'.
      WHEN 'bmp'.
        rv_mime_type = 'image/bmp'.
      WHEN 'svg'.
        rv_mime_type = 'image/svg+xml'.
      WHEN 'ico'.
        rv_mime_type = 'image/x-icon'.
      WHEN 'woff'.
        rv_mime_type = 'font/woff'.
      WHEN 'woff2'.
        rv_mime_type = 'font/woff2'.
      WHEN OTHERS.
        rv_mime_type = 'application/octet-stream'.
    ENDCASE.
  ENDMETHOD.

  METHOD default_class.
    IF iv_mime_type CP 'image/*'.
      rv_class = 'M_IMAGE_L'.
    ELSEIF iv_mime_type CP 'text/*'.
      rv_class = 'M_TEXT_L'.
    ELSE.
      rv_class = 'M_APP_L'.
    ENDIF.
  ENDMETHOD.

  METHOD phio_class.
* the physical class of eg. M_TEXT_L is M_TEXT_P
    DATA lv_class  TYPE string.
    DATA lv_length TYPE i.

    lv_class = iv_lo_class.
    IF lv_class CP '*_L'.
      lv_length = strlen( lv_class ) - 1.
      lv_class = lv_class(lv_length) && 'P'.
    ENDIF.
    rv_class = lv_class.
  ENDMETHOD.

  METHOD timestamp.
    DATA lv_timestamp TYPE timestamp.
    GET TIME STAMP FIELD lv_timestamp.
    rv_timestamp = lv_timestamp.
  ENDMETHOD.

  METHOD new_id.
    rv_id = to_lower( cl_system_uuid=>create_uuid_c32_static( ) ).
  ENDMETHOD.

ENDCLASS.
