CLASS cl_demo_output DEFINITION PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_demo_output.

    CLASS-METHODS write
      IMPORTING
        data TYPE any
        name TYPE string OPTIONAL.

    CLASS-METHODS clear.

    CLASS-METHODS line.

    CLASS-METHODS write_text
      IMPORTING
        text TYPE clike.

    CLASS-METHODS new
      RETURNING
        VALUE(output) TYPE REF TO if_demo_output.

    CLASS-METHODS display
      IMPORTING
        data TYPE any OPTIONAL
        name TYPE string OPTIONAL PREFERRED PARAMETER data.

    CLASS-METHODS display_html
      IMPORTING
        html TYPE csequence.

    CLASS-METHODS display_text
      IMPORTING
        text TYPE clike.

    CLASS-METHODS display_json
      IMPORTING
        json TYPE simple.

    CLASS-METHODS begin_section
      IMPORTING
        title TYPE clike OPTIONAL.

    CLASS-METHODS display_data
      IMPORTING
        value   TYPE any
        name    TYPE string OPTIONAL
        exclude TYPE string OPTIONAL
        include TYPE string OPTIONAL.

    CLASS-METHODS write_data
      IMPORTING
        value   TYPE any
        name    TYPE string OPTIONAL
        exclude TYPE string OPTIONAL
        include TYPE string OPTIONAL.
ENDCLASS.

CLASS cl_demo_output IMPLEMENTATION.
  METHOD write_text.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD display_data.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD write_data.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD begin_section.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD display_json.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD display_text.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD display_html.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD write.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD if_demo_output~write.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD if_demo_output~write_html.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD if_demo_output~begin_section.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD new.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD clear.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD line.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD display.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.

  METHOD if_demo_output~display.
    ASSERT 1 = 'not supported'.
  ENDMETHOD.
ENDCLASS.