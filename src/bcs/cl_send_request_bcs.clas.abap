CLASS cl_send_request_bcs DEFINITION PUBLIC.
  PUBLIC SECTION.
    METHODS set_expires_on
      IMPORTING
        i_expires_on TYPE any
      RAISING
        cx_os_object_not_found.

    METHODS set_send_at
      IMPORTING
        i_send_at TYPE any
      RAISING
        cx_os_object_not_found.

    METHODS set_link_to_outbox
      IMPORTING
        i_link_to_outbox TYPE abap_bool
      RAISING
        cx_os_object_not_found.

    METHODS set_disclosure
      IMPORTING
        i_disclosure TYPE any
      RAISING
      cx_os_object_not_found.

    METHODS create_link
      IMPORTING
        i_object TYPE any
      RAISING
        cx_os_object_not_found.

    CLASS-METHODS getu_ref_by_oid
      IMPORTING
        i_oid         TYPE os_guid
      RETURNING
        VALUE(result) TYPE REF TO cl_send_request_bcs
      RAISING
        cx_send_req_bcs.

    METHODS get_document
      RETURNING
        VALUE(result) TYPE REF TO if_document_bcs
      RAISING
        cx_send_req_bcs.

    METHODS get_sender
      RETURNING
        VALUE(result) TYPE REF TO if_sender_bcs
      RAISING
        cx_send_req_bcs.

    METHODS getu_message_subject_long
      RETURNING
        VALUE(result) TYPE string
      RAISING
        cx_send_req_bcs.

    METHODS add_recipient
      IMPORTING
        i_recipient  TYPE REF TO if_recipient_bcs
        i_express    TYPE abap_bool OPTIONAL
        i_copy       TYPE abap_bool OPTIONAL
        i_blind_copy TYPE abap_bool OPTIONAL
        i_no_forward TYPE abap_bool OPTIONAL
        i_resend     TYPE abap_bool OPTIONAL
      RAISING
        cx_send_req_bcs.

    METHODS remove_recipients
      RAISING
        cx_send_req_bcs.

    METHODS get_recipients
      RETURNING
        VALUE(result) TYPE bcsy_re
      RAISING
        cx_send_req_bcs.

    METHODS set_message_subject
      IMPORTING
        ip_subject TYPE string
      RAISING
        cx_send_req_bcs.

    METHODS getu_inbound_mail
      RETURNING
        VALUE(result) TYPE REF TO if_bcs_inb_mail
      RAISING
        cx_send_req_bcs.

  PRIVATE SECTION.
    DATA mt_recipients TYPE bcsy_re.
ENDCLASS.

CLASS cl_send_request_bcs IMPLEMENTATION.
  METHOD add_recipient.
    DATA ls_recipient LIKE LINE OF mt_recipients.

    ls_recipient-recipient  = i_recipient.
    ls_recipient-express    = i_express.
    ls_recipient-copy       = i_copy.
    ls_recipient-blind_copy = i_blind_copy.
    ls_recipient-no_forward = i_no_forward.
    APPEND ls_recipient TO mt_recipients.
  ENDMETHOD.

  METHOD remove_recipients.
    CLEAR mt_recipients.
  ENDMETHOD.

  METHOD get_recipients.
    result = mt_recipients.
  ENDMETHOD.

  METHOD set_message_subject.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD getu_inbound_mail.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD getu_ref_by_oid.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD get_document.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD get_sender.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD getu_message_subject_long.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD set_disclosure.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD set_link_to_outbox.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD set_send_at.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD set_expires_on.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD create_link.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

ENDCLASS.