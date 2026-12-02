CLASS lcl_recipient DEFINITION FINAL.
  PUBLIC SECTION.
    INTERFACES if_recipient_bcs.
ENDCLASS.

CLASS lcl_recipient IMPLEMENTATION.
  METHOD if_recipient_bcs~resolve.
    CLEAR e_addresses.
  ENDMETHOD.
ENDCLASS.

CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PRIVATE SECTION.
    METHODS add_and_get_recipients FOR TESTING RAISING cx_bcs.
    METHODS remove_recipients FOR TESTING RAISING cx_bcs.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD add_and_get_recipients.
    DATA lo_request    TYPE REF TO cl_send_request_bcs.
    DATA lo_recipient  TYPE REF TO if_recipient_bcs.
    DATA lt_recipients TYPE bcsy_re.
    FIELD-SYMBOLS <ls_recipient> TYPE recip_bcs.

    CREATE OBJECT lo_request.
    CREATE OBJECT lo_recipient TYPE lcl_recipient.
    lo_request->add_recipient( i_recipient = lo_recipient
                               i_copy      = abap_true
                               i_resend    = abap_true ).

    lt_recipients = lo_request->get_recipients( ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( lt_recipients )
      exp = 1 ).
    LOOP AT lt_recipients ASSIGNING <ls_recipient>.
      cl_abap_unit_assert=>assert_equals(
        act = <ls_recipient>-recipient
        exp = lo_recipient ).
      cl_abap_unit_assert=>assert_equals(
        act = <ls_recipient>-copy
        exp = abap_true ).
    ENDLOOP.
  ENDMETHOD.

  METHOD remove_recipients.
    DATA lo_request   TYPE REF TO cl_send_request_bcs.
    DATA lo_recipient TYPE REF TO if_recipient_bcs.

    CREATE OBJECT lo_request.
    CREATE OBJECT lo_recipient TYPE lcl_recipient.
    lo_request->add_recipient( lo_recipient ).
    lo_request->remove_recipients( ).
    cl_abap_unit_assert=>assert_initial( lo_request->get_recipients( ) ).
  ENDMETHOD.

ENDCLASS.
