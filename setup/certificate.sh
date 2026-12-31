#!/bin/sh
# Makes the certificate Documenso signs with. It vouches for itself: readers such as Adobe Acrobat can tell that a signed
# document was not changed, but do not know who issued the certificate.
set -eu
umask 077
target=/certificate/cert.p12

if [ ! -s "$target" ]; then
  work="$(mktemp -d)"
  # A certificate name holds at most 64 characters.
  name="$(printf 'Documenso at %s' "$DEPLOYER_DOMAIN" | cut -c1-64)"
  openssl req -x509 -newkey rsa:3072 -nodes -sha256 -days 3650 -subj "/CN=$name" \
    -addext 'keyUsage=critical,digitalSignature,nonRepudiation' -addext 'basicConstraints=critical,CA:FALSE' \
    -keyout "$work/key.pem" -out "$work/cert.pem" 2>/dev/null
  openssl pkcs12 -export -inkey "$work/key.pem" -in "$work/cert.pem" -out "$target.new" -passout env:CERTIFICATE_PASSPHRASE
  rm -rf "$work"
  mv "$target.new" "$target"
  echo "made the signing certificate"
fi

# Documenso runs as this user.
chown -R 1001 /certificate
chmod 500 /certificate
chmod 400 "$target"
