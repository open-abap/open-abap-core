CLASS cl_abap_container_utilities DEFINITION PUBLIC.
  PUBLIC SECTION.

    CLASS-METHODS fill_container_c
      IMPORTING
        im_value     TYPE any
      EXPORTING
        ex_container TYPE csequence
      EXCEPTIONS
        illegal_parameter_type.

    CLASS-METHODS read_container_c
      IMPORTING
        im_container TYPE csequence
      EXPORTING
        ex_value     TYPE any
      EXCEPTIONS
        illegal_parameter_type.

ENDCLASS.

CLASS cl_abap_container_utilities IMPLEMENTATION.

  METHOD fill_container_c.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD read_container_c.
* SAP casts the container to the type of ex_value, for flat character
* targets this means the leading characters of the container
    CLEAR ex_value.
    CASE cl_abap_typedescr=>describe_by_data( ex_value )->type_kind.
      WHEN cl_abap_typedescr=>typekind_char.
        ex_value = im_container.
      WHEN OTHERS.
        ASSERT 1 = 'todo'.
    ENDCASE.
  ENDMETHOD.

ENDCLASS.
