#!/bin/sh
# Turns what the Deployer gives into Documenso's settings, then starts it.
set -eu
cd /app/apps/remix

# Without a domain, nobody makes an account on their own. An administrator still can, for anybody.
if [ -n "$SIGNUP_DOMAINS" ]; then
  export NEXT_PRIVATE_ALLOWED_SIGNUP_DOMAINS="$SIGNUP_DOMAINS"
else
  export NEXT_PUBLIC_DISABLE_SIGNUP=true
fi

export NEXT_PRIVATE_SMTP_TRANSPORT=smtp-auth NEXT_PRIVATE_SMTP_HOST="$MAIL_HOST" NEXT_PRIVATE_SMTP_PORT="$MAIL_PORT"
if [ "$MAIL_SECURITY" = tls ]; then export NEXT_PRIVATE_SMTP_SECURE=true; fi
if [ -n "$MAIL_USERNAME" ]; then export NEXT_PRIVATE_SMTP_USERNAME="$MAIL_USERNAME" NEXT_PRIVATE_SMTP_PASSWORD="$MAIL_PASSWORD"; fi

# An address, or a name with one: Docs <docs@example.com>
name=Documenso
address="$MAIL_FROM"
case "$MAIL_FROM" in
  *"<"*">"*)
    address="${MAIL_FROM##*<}"
    address="${address%%>*}"
    given="$(printf %s "${MAIL_FROM%<*}" | sed 's/^[[:space:]"]*//; s/[[:space:]"]*$//')"
    name="${given:-$name}" ;;
esac
export NEXT_PRIVATE_SMTP_FROM_NAME="$name" NEXT_PRIVATE_SMTP_FROM_ADDRESS="$address"

if [ -n "$OIDC_ISSUER" ]; then
  export NEXT_PRIVATE_OIDC_WELL_KNOWN="${OIDC_ISSUER%/}/.well-known/openid-configuration"
  export NEXT_PRIVATE_OIDC_CLIENT_ID="$OIDC_CLIENT_ID" NEXT_PRIVATE_OIDC_CLIENT_SECRET="$OIDC_CLIENT_SECRET"
  export NEXT_PRIVATE_OIDC_PROVIDER_LABEL="${OIDC_NAME:-single sign-on}"
  # These two leave out whether an address is verified, and Documenso would turn everybody away. Their addresses are set by
  # the company's own administrators.
  case "$OIDC_ISSUER" in
    https://login.microsoftonline.com/common/* | https://login.microsoftonline.com/organizations/* | https://login.microsoftonline.com/consumers/*) ;;
    https://login.microsoftonline.com/* | https://*.okta.com | https://*.okta.com/* | https://*.oktapreview.com | https://*.okta-emea.com)
      export NEXT_PRIVATE_OIDC_SKIP_VERIFY=true ;;
  esac
fi

unset MAIL_PASSWORD OIDC_CLIENT_SECRET
exec sh start.sh
