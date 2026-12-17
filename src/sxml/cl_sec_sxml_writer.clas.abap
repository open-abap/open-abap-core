CLASS cl_sec_sxml_writer DEFINITION PUBLIC.
  PUBLIC SECTION.
    CONSTANTS co_aes128_algorithm TYPE string VALUE 'http://www.w3.org/2001/04/xmlenc#aes128-cbc' ##NO_TEXT.
    CONSTANTS co_aes192_algorithm TYPE string VALUE 'http://www.w3.org/2001/04/xmlenc#aes192-cbc' ##NO_TEXT.
    CONSTANTS co_aes256_algorithm TYPE string VALUE 'http://www.w3.org/2001/04/xmlenc#aes256-cbc' ##NO_TEXT.
    CONSTANTS co_tdes_algorithm TYPE string VALUE 'http://www.w3.org/2001/04/xmlenc#tripledes-cbc' ##NO_TEXT.

    CLASS-METHODS crypt_aes_ctr
      IMPORTING
        input     TYPE xstring
        key       TYPE xstring
        iv        TYPE xstring
        algorithm TYPE string DEFAULT co_aes128_algorithm
      EXPORTING
        result    TYPE xstring.

    CLASS-METHODS generate_key
      IMPORTING
        algorithm  TYPE string
      RETURNING
        VALUE(key) TYPE xstring.

    CLASS-METHODS encrypt
      IMPORTING
        plaintext  TYPE xstring
        key        TYPE xstring
        algorithm  TYPE string DEFAULT co_tdes_algorithm
      EXPORTING
        ciphertext TYPE xstring.
ENDCLASS.

CLASS cl_sec_sxml_writer IMPLEMENTATION.

  METHOD generate_key.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD encrypt.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD crypt_aes_ctr.
    DATA lv_algo TYPE string.

    CASE algorithm.
      WHEN co_aes128_algorithm.
        lv_algo = 'aes-128-ctr'.
      WHEN co_aes256_algorithm.
        lv_algo = 'aes-256-ctr'.
      WHEN OTHERS.
        ASSERT 1 = 'todo'.
    ENDCASE.

* Web Crypto (browsers, Node.js 19+), else the Node.js crypto module;
* counter length 128: the whole counter block is incremented, as for the OpenSSL aes-*-ctr ciphers
    WRITE '@KERNEL const toBytes = (hex) => Uint8Array.from(hex.match(/../g) || [], (h) => parseInt(h, 16));'.
    WRITE '@KERNEL let decrypted;'.
    WRITE '@KERNEL if (globalThis.crypto?.subtle) {'.
    WRITE '@KERNEL   const js_key = await globalThis.crypto.subtle.importKey("raw", toBytes(key.get()), "AES-CTR", false, ["decrypt"]);'.
    WRITE '@KERNEL   const params = {name: "AES-CTR", counter: toBytes(iv.get()), length: 128};'.
    WRITE '@KERNEL   decrypted = new Uint8Array(await globalThis.crypto.subtle.decrypt(params, js_key, toBytes(input.get())));'.
    WRITE '@KERNEL } else {'.
    WRITE '@KERNEL   const crypto = await import("crypto");'.
    WRITE '@KERNEL   const cipher = crypto.createDecipheriv(lv_algo.get(), Buffer.from(key.get(), "hex"), Buffer.from(iv.get(), "hex"));'.
    WRITE '@KERNEL   decrypted = cipher.update(Buffer.from(input.get(), "hex"));'.
    WRITE '@KERNEL }'.
    WRITE '@KERNEL result.set(Array.from(decrypted, (b) => b.toString(16).padStart(2, "0")).join("").toUpperCase());'.
  ENDMETHOD.

ENDCLASS.