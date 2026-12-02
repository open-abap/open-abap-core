CLASS cx_st_error DEFINITION PUBLIC INHERITING FROM cx_transformation_error.
  PUBLIC SECTION.
    DATA xml_offset TYPE i READ-ONLY.

    METHODS get_st_source_position
      EXPORTING
        main_name TYPE string
        prog_name TYPE string
        line      TYPE i
        valid     TYPE abap_bool.
ENDCLASS.

CLASS cx_st_error IMPLEMENTATION.

  METHOD get_st_source_position.
* todo, the position in the transformation is not known
    CLEAR main_name.
    CLEAR prog_name.
    CLEAR line.
    valid = abap_false.
  ENDMETHOD.

ENDCLASS.