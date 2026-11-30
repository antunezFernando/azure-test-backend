#!/usr/bin/env bash
source ~/azure-learn.env

ok()   { echo -e "  \e[32m✔\e[0m $1"; }
fail() { echo -e "  \e[31m✘\e[0m $1"; }

echo "1) Variables"
for v in suffix rgBack rgFront apiApp webApp pgServer pgUser pgPass location; do
  if [ -n "${!v}" ]; then
    [ "$v" = "pgPass" ] && ok "$v = (hidden)" || ok "$v = ${!v}"
  else
    fail "$v is empty"
  fi
done

echo "2) Azure login"
acct=$(az account show --query "user.name" -o tsv 2>/dev/null) \
  && ok "Signed in as $acct" || fail "Not signed in (run az login)"

echo "3) Resources"
az group show --name "$rgBack" -o none 2>/dev/null \
  && ok "Resource group $rgBack exists" || fail "Resource group $rgBack not found"

state=$(az postgres flexible-server show --resource-group "$rgBack" --name "$pgServer" --query state -o tsv 2>/dev/null)
[ -n "$state" ] && ok "Postgres $pgServer exists (state: $state)" || fail "Postgres $pgServer not found"

az postgres flexible-server db show --resource-group "$rgBack" --server-name "$pgServer" --name appdb -o none 2>/dev/null \
  && ok "Database appdb exists" || fail "Database appdb not found"

echo "4) Database connection"
if command -v psql >/dev/null; then
  PGPASSWORD="$pgPass" psql "host=$pgServer.postgres.database.azure.com port=5432 dbname=appdb user=$pgUser sslmode=require connect_timeout=10" \
    -c "select 'connected' as status;" -tA >/dev/null 2>&1 \
    && ok "Connected to appdb with your password" \
    || fail "Could not connect (check password, firewall rule, or whether the server is stopped)"
else
  fail "psql not installed (sudo apt install -y postgresql-client)"
fi