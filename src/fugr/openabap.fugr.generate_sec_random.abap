FUNCTION generate_sec_random.

  ASSERT length > 0.

* Web Crypto (browsers, Node.js 19+), else the Node.js crypto module
  WRITE '@KERNEL const bytes = new Uint8Array(length.get());'.
  WRITE '@KERNEL if (globalThis.crypto?.getRandomValues) {'.
* getRandomValues fills at most 65536 bytes per call
  WRITE '@KERNEL   for (let i = 0; i < bytes.length; i += 65536) globalThis.crypto.getRandomValues(bytes.subarray(i, i + 65536));'.
  WRITE '@KERNEL } else {'.
  WRITE '@KERNEL   const crypto = await import("crypto");'.
  WRITE '@KERNEL   bytes.set(crypto.randomBytes(bytes.length));'.
  WRITE '@KERNEL }'.
  WRITE '@KERNEL random.set(Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("").toUpperCase());'.
*  WRITE '@KERNEL console.dir(random);'.

ENDFUNCTION.