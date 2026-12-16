#!/bin/sh
# Test editor: append a value whose DEC marker is missing its closing ]!
# (issue #247). eyaml edit must refuse to save this rather than storing the
# value in plain text.
printf '\ndangling_secret: DEC::PKCS7[supersecret\n' >> "$1"
