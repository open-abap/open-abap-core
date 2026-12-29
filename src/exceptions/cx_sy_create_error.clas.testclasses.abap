CLASS ltcl_test DEFINITION FOR TESTING RISK LEVEL HARMLESS DURATION SHORT FINAL.

  PRIVATE SECTION.
    METHODS create_object FOR TESTING RAISING cx_root.
    METHODS create_data FOR TESTING RAISING cx_root.

ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.

  METHOD create_object.

    DATA lo_foo TYPE REF TO object.

    TRY.
        CREATE OBJECT lo_foo TYPE ('ZCL_DOES_NOT_EXIST').
        cl_abap_unit_assert=>fail( ).
      CATCH cx_sy_create_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD create_data.

    DATA lr_foo TYPE REF TO data.

    TRY.
        CREATE DATA lr_foo TYPE ('ZDOES_NOT_EXIST').
        cl_abap_unit_assert=>fail( ).
      CATCH cx_sy_create_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
