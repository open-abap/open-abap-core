INTERFACE if_bcs_inb_mail PUBLIC.

  "! the received mail as it came in, in MIME format
  METHODS get_mime
    RETURNING
      VALUE(result) TYPE xstring
    RAISING
      cx_bcs.

ENDINTERFACE.
