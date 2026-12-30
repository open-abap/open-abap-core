FUNCTION conversion_exit_alpha_input.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(INPUT) TYPE  CLIKE
*"  EXPORTING
*"     VALUE(OUTPUT) TYPE  CLIKE
*"----------------------------------------------------------------------

  DATA lv_len  TYPE i.
  DATA lv_type TYPE c LENGTH 1.
  DATA lv_tmp  TYPE string.

  IF input CN |0123456789 |.
    output = input.
    RETURN.
  ENDIF.

  lv_tmp = input.
* hmm, perhaps this CONDENSE can be removed?
  CONDENSE lv_tmp.

* pad to the length of the output, or of the input when the output is a string or date
  DESCRIBE FIELD output TYPE lv_type.
  IF lv_type = 'g' OR lv_type = 'D'.
    DESCRIBE FIELD input TYPE lv_type.
    IF lv_type = 'g' OR lv_type = 'D'.
      output = input.
      RETURN.
    ENDIF.
    DESCRIBE FIELD input LENGTH lv_len IN CHARACTER MODE.
  ELSE.
    DESCRIBE FIELD output LENGTH lv_len IN CHARACTER MODE.
  ENDIF.

  IF lv_tmp IS INITIAL.
    CLEAR output.
    RETURN.
  ENDIF.

  IF strlen( lv_tmp ) < lv_len.
    lv_tmp = repeat( val = '0'
                     occ = lv_len - strlen( lv_tmp ) ) && lv_tmp.
  ENDIF.

  output = lv_tmp.

ENDFUNCTION.