INTERFACE if_os_ca_instance PUBLIC.

  METHODS get_changed
    RETURNING
      VALUE(result) TYPE ostyp_ref_tab.

  METHODS get_created
    RETURNING
      VALUE(result) TYPE ostyp_ref_tab.

  METHODS get_deleted
    RETURNING
      VALUE(result) TYPE ostyp_ref_tab.

  METHODS get_loaded
    RETURNING
      VALUE(result) TYPE ostyp_ref_tab.

  METHODS get_not_loaded
    RETURNING
      VALUE(result) TYPE ostyp_ref_tab.

  METHODS get_transient
    RETURNING
      VALUE(result) TYPE ostyp_ref_tab.

ENDINTERFACE.
