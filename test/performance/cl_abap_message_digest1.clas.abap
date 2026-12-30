CLASS cl_abap_message_digest1 DEFINITION PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS run.
ENDCLASS.

CLASS cl_abap_message_digest1 IMPLEMENTATION.
  METHOD run.
* SHA1 of 4 MB, five times, plus many small hashes
    DATA lv_data TYPE xstring.
    DATA lv_hash TYPE string.

    lv_data = '00112233445566778899AABBCCDDEEFF'.

    DO 1000 TIMES.
      cl_abap_message_digest=>calculate_hash_for_raw(
        EXPORTING
          if_data       = lv_data
        IMPORTING
          ef_hashstring = lv_hash ).
    ENDDO.

    DO 18 TIMES.
      CONCATENATE lv_data lv_data INTO lv_data IN BYTE MODE.
    ENDDO.

    DO 5 TIMES.
      cl_abap_message_digest=>calculate_hash_for_raw(
        EXPORTING
          if_data       = lv_data
        IMPORTING
          ef_hashstring = lv_hash ).
    ENDDO.
  ENDMETHOD.
ENDCLASS.
