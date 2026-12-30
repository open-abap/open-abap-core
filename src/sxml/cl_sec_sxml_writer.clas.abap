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

    CLASS-METHODS decrypt
      IMPORTING
        ciphertext TYPE xstring
        key        TYPE xstring
        algorithm  TYPE string DEFAULT co_tdes_algorithm
      EXPORTING
        plaintext  TYPE xstring.

  PRIVATE SECTION.
    CLASS-METHODS cbc_cipher
      IMPORTING
        algorithm     TYPE string
        key           TYPE xstring
      RETURNING
        VALUE(result) TYPE string.
ENDCLASS.

CLASS cl_sec_sxml_writer IMPLEMENTATION.

  METHOD generate_key.
    ASSERT 1 = 'todo'.
  ENDMETHOD.

  METHOD cbc_cipher.
* the Node.js cipher name of an XML Encryption block cipher in CBC mode
    CASE algorithm.
      WHEN co_aes128_algorithm.
        result = 'aes-128-cbc'.
        ASSERT xstrlen( key ) = 16.
      WHEN co_aes192_algorithm.
        result = 'aes-192-cbc'.
        ASSERT xstrlen( key ) = 24.
      WHEN co_aes256_algorithm.
        result = 'aes-256-cbc'.
        ASSERT xstrlen( key ) = 32.
      WHEN OTHERS.
        ASSERT 1 = 'todo'.
    ENDCASE.
  ENDMETHOD.

  METHOD encrypt.
* XML Encryption block cipher: a random IV of 16 bytes in front of the
* cipher text, the last block padded - every pad byte the pad length, which
* also satisfies the XML Encryption padding (only the last byte is read)
    DATA lv_cipher TYPE string.

    lv_cipher = cbc_cipher( algorithm = algorithm
                            key       = key ).

* no Buffer with Web Crypto, browsers do not have it
    WRITE '@KERNEL const digit = (c) => (c & 15) + (c >> 6) * 9;'.
    WRITE '@KERNEL const toBytes = (hex) => {'.
    WRITE '@KERNEL   const bytes = new Uint8Array(hex.length / 2);'.
    WRITE '@KERNEL   for (let i = 0; i < bytes.length; i++) {'.
    WRITE '@KERNEL     bytes[i] = digit(hex.charCodeAt(i * 2)) * 16 + digit(hex.charCodeAt(i * 2 + 1));'.
    WRITE '@KERNEL   }'.
    WRITE '@KERNEL   return bytes;'.
    WRITE '@KERNEL };'.
    WRITE '@KERNEL const iv = new Uint8Array(16);'.
    WRITE '@KERNEL let encrypted;'.
    WRITE '@KERNEL if (globalThis.crypto?.subtle) {'.
    WRITE '@KERNEL   globalThis.crypto.getRandomValues(iv);'.
    WRITE '@KERNEL   const js_key = await globalThis.crypto.subtle.importKey("raw", toBytes(key.get()), "AES-CBC", false, ["encrypt"]);'.
    WRITE '@KERNEL   encrypted = new Uint8Array(await globalThis.crypto.subtle.encrypt({name: "AES-CBC", iv}, js_key, toBytes(plaintext.get())));'.
    WRITE '@KERNEL } else {'.
    WRITE '@KERNEL   const crypto = await import("crypto");'.
    WRITE '@KERNEL   iv.set(crypto.randomBytes(16));'.
    WRITE '@KERNEL   const cipher = crypto.createCipheriv(lv_cipher.get(), Buffer.from(key.get(), "hex"), iv);'.
    WRITE '@KERNEL   encrypted = Buffer.concat([cipher.update(Buffer.from(plaintext.get(), "hex")), cipher.final()]);'.
    WRITE '@KERNEL }'.
    WRITE '@KERNEL const hex = (bytes) => Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("").toUpperCase();'.
    WRITE '@KERNEL ciphertext.set(hex(iv) + hex(encrypted));'.
  ENDMETHOD.

  METHOD decrypt.
* the IV of 16 bytes, then the cipher text; the padding is taken off by its
* last byte only, as XML Encryption says (its pad bytes may be random)
    DATA lv_cipher TYPE string.

    lv_cipher = cbc_cipher( algorithm = algorithm
                            key       = key ).
    ASSERT xstrlen( ciphertext ) >= 32.
    ASSERT xstrlen( ciphertext ) MOD 16 = 0.

* no Buffer with Web Crypto, browsers do not have it
    WRITE '@KERNEL const digit = (c) => (c & 15) + (c >> 6) * 9;'.
    WRITE '@KERNEL const toBytes = (hex) => {'.
    WRITE '@KERNEL   const bytes = new Uint8Array(hex.length / 2);'.
    WRITE '@KERNEL   for (let i = 0; i < bytes.length; i++) {'.
    WRITE '@KERNEL     bytes[i] = digit(hex.charCodeAt(i * 2)) * 16 + digit(hex.charCodeAt(i * 2 + 1));'.
    WRITE '@KERNEL   }'.
    WRITE '@KERNEL   return bytes;'.
    WRITE '@KERNEL };'.
    WRITE '@KERNEL const all = toBytes(ciphertext.get());'.
    WRITE '@KERNEL const iv = all.slice(0, 16);'.
    WRITE '@KERNEL const data = all.slice(16);'.
    WRITE '@KERNEL let decrypted;'.
    WRITE '@KERNEL if (globalThis.crypto?.subtle) {'.
* Web Crypto always checks PKCS#7 padding: append one block that decrypts to
* a full pad block, take it off again, then the XML Encryption padding
    WRITE '@KERNEL   const js_key = await globalThis.crypto.subtle.importKey("raw", toBytes(key.get()), "AES-CBC", false, ["encrypt", "decrypt"]);'.
    WRITE '@KERNEL   const last = data.slice(data.length - 16);'.
    WRITE '@KERNEL   const pad = new Uint8Array(await globalThis.crypto.subtle.encrypt({name: "AES-CBC", iv: last}, js_key, new Uint8Array(0)));'.
    WRITE '@KERNEL   const joined = new Uint8Array(data.length + 16);'.
    WRITE '@KERNEL   joined.set(data);'.
    WRITE '@KERNEL   joined.set(pad.slice(0, 16), data.length);'.
    WRITE '@KERNEL   decrypted = new Uint8Array(await globalThis.crypto.subtle.decrypt({name: "AES-CBC", iv}, js_key, joined));'.
    WRITE '@KERNEL } else {'.
    WRITE '@KERNEL   const crypto = await import("crypto");'.
    WRITE '@KERNEL   const decipher = crypto.createDecipheriv(lv_cipher.get(), Buffer.from(key.get(), "hex"), iv);'.
    WRITE '@KERNEL   decipher.setAutoPadding(false);'.
    WRITE '@KERNEL   decrypted = new Uint8Array(Buffer.concat([decipher.update(data), decipher.final()]));'.
    WRITE '@KERNEL }'.
    WRITE '@KERNEL const padLength = decrypted[decrypted.length - 1];'.
    WRITE '@KERNEL if (padLength < 1 || padLength > 16) { throw new Error("CL_SEC_SXML_WRITER=>DECRYPT: bad padding"); }'.
    WRITE '@KERNEL decrypted = decrypted.slice(0, decrypted.length - padLength);'.
    WRITE '@KERNEL plaintext.set(Array.from(decrypted, (b) => b.toString(16).padStart(2, "0")).join("").toUpperCase());'.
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
* no Buffer with Web Crypto, browsers do not have it
    WRITE '@KERNEL const digit = (c) => (c & 15) + (c >> 6) * 9;'.
    WRITE '@KERNEL const toBytes = (hex) => {'.
    WRITE '@KERNEL   const bytes = new Uint8Array(hex.length / 2);'.
    WRITE '@KERNEL   for (let i = 0; i < bytes.length; i++) {'.
    WRITE '@KERNEL     bytes[i] = digit(hex.charCodeAt(i * 2)) * 16 + digit(hex.charCodeAt(i * 2 + 1));'.
    WRITE '@KERNEL   }'.
    WRITE '@KERNEL   return bytes;'.
    WRITE '@KERNEL };'.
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