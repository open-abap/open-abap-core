INTERFACE if_recipient_bcs PUBLIC.

  "! the addresses the recipient stands for
  METHODS resolve
    EXPORTING
      e_addresses TYPE bcsy_resv
    RAISING
      cx_address_bcs.

ENDINTERFACE.
