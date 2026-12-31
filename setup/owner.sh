#!/bin/sh
set -eu
cd /app/apps/remix
npx prisma migrate deploy --schema ../../packages/prisma/schema.prisma
exec node /setup/owner.mjs
