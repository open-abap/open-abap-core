CLASS cl_document_bcs DEFINITION PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_document_bcs.

    TYPES ty_doctp TYPE c LENGTH 3.

    CLASS-METHODS create_document
      IMPORTING
        i_type        TYPE clike
        i_subject     TYPE clike
        i_text        TYPE any OPTIONAL
        i_hex         TYPE any OPTIONAL
        i_length      TYPE clike OPTIONAL
        i_importance  TYPE any OPTIONAL
        i_sensitivity TYPE any OPTIONAL
        i_sender      TYPE REF TO if_sender_bcs OPTIONAL
        i_header      TYPE soli_tab OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO cl_document_bcs
      RAISING
        cx_bcs.

    CLASS-METHODS create_from_text
      IMPORTING
        i_text        TYPE any
        i_subject     TYPE clike
        i_importance  TYPE any OPTIONAL
        i_sensitivity TYPE any OPTIONAL
        i_language    TYPE sy-langu DEFAULT sy-langu
      RETURNING
        VALUE(result) TYPE REF TO cl_document_bcs
      RAISING
        cx_document_bcs.

    METHODS set_subject
      IMPORTING
        i_subject TYPE clike
      RAISING
        cx_document_bcs.

    CLASS-METHODS string_to_soli
      IMPORTING
        ip_string      TYPE string
      RETURNING
        VALUE(rt_soli) TYPE soli_tab.

    METHODS add_attachment
      IMPORTING
        i_attachment_type     TYPE clike
        i_attachment_subject  TYPE clike
        i_attachment_size     TYPE any OPTIONAL
        i_att_content_text    TYPE any OPTIONAL
        i_att_content_hex     TYPE any OPTIONAL
        i_attachment_header   TYPE soli_tab OPTIONAL
        i_attachment_language TYPE sy-langu DEFAULT space
        i_attachment_filename TYPE clike OPTIONAL
      RAISING
        cx_bcs.

    METHODS get_doctp
      RETURNING
        VALUE(result) TYPE ty_doctp
      RAISING
        cx_os_object_not_found.

    CLASS-METHODS xstring_to_solix
      IMPORTING
        ip_xstring      TYPE xstring
      RETURNING
        VALUE(rt_solix) TYPE solix_tab.

    METHODS set_importance
      IMPORTING
        i_importance TYPE any
      RAISING
        cx_os_object_not_found.

    METHODS set_sensitivity
      IMPORTING
        i_sensitivity TYPE any
      RAISING
        cx_os_object_not_found.

    METHODS add_document_as_attachment
      IMPORTING
        im_document TYPE REF TO if_document_bcs
      RAISING
        cx_document_bcs.

ENDCLASS.

CLASS cl_document_bcs IMPLEMENTATION.
  METHOD create_from_text.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD set_subject.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_document_bcs~get_body_part_count.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD get_doctp.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_document_bcs~get_body_part_attributes.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD if_document_bcs~get_body_part_content.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD add_document_as_attachment.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD set_sensitivity.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD set_importance.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD xstring_to_solix.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD create_document.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD string_to_soli.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD add_attachment.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

ENDCLASS.
