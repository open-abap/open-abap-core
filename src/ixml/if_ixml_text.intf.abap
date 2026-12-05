INTERFACE if_ixml_text PUBLIC.
  INTERFACES if_ixml_node.

  ALIASES get_type FOR if_ixml_node~get_type.
  ALIASES get_value FOR if_ixml_node~get_value.
  ALIASES set_value FOR if_ixml_node~set_value.

  METHODS ws_only
    RETURNING
      VALUE(rval) TYPE boolean.
ENDINTERFACE.
