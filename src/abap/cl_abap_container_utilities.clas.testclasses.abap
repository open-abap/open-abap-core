CLASS ltcl_read_container_c DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS char_container FOR TESTING.
    METHODS string_container FOR TESTING.

ENDCLASS.

CLASS ltcl_read_container_c IMPLEMENTATION.

  METHOD char_container.

    DATA lv_container TYPE c LENGTH 10 VALUE 'helloworld'.
    DATA lv_value     TYPE c LENGTH 5.

    cl_abap_container_utilities=>read_container_c(
      EXPORTING
        im_container = lv_container
      IMPORTING
        ex_value     = lv_value ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_value
      exp = 'hello' ).

  ENDMETHOD.

  METHOD string_container.

    DATA lv_text  TYPE string VALUE `foo helloworld`.
    DATA lv_value TYPE c LENGTH 5.

    SPLIT lv_text AT space INTO DATA(lv_dummy) DATA(lv_container).

    cl_abap_container_utilities=>read_container_c(
      EXPORTING
        im_container = lv_container
      IMPORTING
        ex_value     = lv_value ).

    cl_abap_unit_assert=>assert_equals(
      act = lv_value
      exp = 'hello' ).

  ENDMETHOD.

ENDCLASS.
