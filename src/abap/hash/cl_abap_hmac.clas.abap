CLASS cl_abap_hmac DEFINITION PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS calculate_hmac_for_raw
      IMPORTING
        if_algorithm     TYPE string DEFAULT 'SHA1'
        if_key           TYPE xstring
        if_data          TYPE xstring
        if_length        TYPE i OPTIONAL
      EXPORTING
        ef_hmacstring    TYPE string
        ef_hmacxstring   TYPE xstring
        ef_hmacb64string TYPE string
      RAISING
        cx_abap_message_digest.

    CLASS-METHODS calculate_hmac_for_char
      IMPORTING
        if_algorithm     TYPE string DEFAULT 'SHA1'
        if_key           TYPE xstring
        if_data          TYPE string
      EXPORTING
        ef_hmacstring    TYPE string
        ef_hmacxstring   TYPE xstring
        ef_hmacb64string TYPE string
      RAISING
        cx_abap_message_digest.

    CLASS-METHODS string_to_xstring
      IMPORTING
        if_input         TYPE string
      RETURNING
        VALUE(er_output) TYPE xstring
      RAISING
        cx_abap_message_digest.
ENDCLASS.

CLASS cl_abap_hmac IMPLEMENTATION.
  METHOD calculate_hmac_for_raw.

    DATA lv_algorithm TYPE string.

    CLEAR ef_hmacstring.
    CLEAR ef_hmacxstring.

    " todo,
    ASSERT if_length = 0.

* validates the name the same way the digest class does (raises for unknown algorithms)
    cl_abap_message_digest=>get_instance( if_algorithm ).
    lv_algorithm = to_lower( if_algorithm ).
    REPLACE ALL OCCURRENCES OF '-' IN lv_algorithm WITH ''.

    IF if_key IS INITIAL.
      cl_abap_message_digest=>calculate_hash_for_raw(
        EXPORTING
          if_algorithm  = if_algorithm
          if_data       = if_data
        IMPORTING
          ef_hashstring = ef_hmacstring ).
    ELSE.
* Web Crypto (browsers, Node.js 19+) for the SHA family, else the Node.js crypto module
      WRITE '@KERNEL const toBytes = (hex) => Uint8Array.from(hex.match(/../g) || [], (h) => parseInt(h, 16));'.
      WRITE '@KERNEL const web = {sha1: "SHA-1", sha256: "SHA-256", sha384: "SHA-384", sha512: "SHA-512"}[lv_algorithm.get()];'.
      WRITE '@KERNEL if (web !== undefined && globalThis.crypto?.subtle) {'.
      WRITE '@KERNEL   const key = await globalThis.crypto.subtle.importKey("raw", toBytes(if_key.get()), {name: "HMAC", hash: web}, false, ["sign"]);'.
      WRITE '@KERNEL   const mac = new Uint8Array(await globalThis.crypto.subtle.sign("HMAC", key, toBytes(if_data.get())));'.
      WRITE '@KERNEL   ef_hmacstring.set(Array.from(mac, (b) => b.toString(16).padStart(2, "0")).join("").toUpperCase());'.
      WRITE '@KERNEL } else {'.
      WRITE '@KERNEL   const crypto = await import("crypto");'.
      WRITE '@KERNEL   ef_hmacstring.set(crypto.createHmac(lv_algorithm.get(), Buffer.from(if_key.get(), "hex")).update(if_data.get(), "hex").digest("hex").toUpperCase());'.
      WRITE '@KERNEL }'.
    ENDIF.

    WRITE '@KERNEL ef_hmacb64string.set(Buffer.from(ef_hmacstring.get(), "hex").toString("base64"));'.

    ef_hmacxstring = ef_hmacstring.

  ENDMETHOD.

  METHOD calculate_hmac_for_char.
    DATA lv_xstr TYPE xstring.

* convert to utf8
    lv_xstr = string_to_xstring( if_data ).

    calculate_hmac_for_raw(
      EXPORTING
        if_algorithm     = if_algorithm
        if_key           = if_key
        if_data          = lv_xstr
      IMPORTING
        ef_hmacstring    = ef_hmacstring
        ef_hmacxstring   = ef_hmacxstring
        ef_hmacb64string = ef_hmacb64string ).
  ENDMETHOD.

  METHOD string_to_xstring.
    er_output = cl_abap_codepage=>convert_to( if_input ).
  ENDMETHOD.
ENDCLASS.
