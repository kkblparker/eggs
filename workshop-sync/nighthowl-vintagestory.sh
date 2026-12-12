#!/bin/bash
# NightHowl Vintage Story launcher - the egg's startup command runs this.
#
# Passes the panel's settings to the server with --withconfig, which applies
# them on every start (no config file editing needed, works on the very first
# boot). Values are escaped for the single-quoted JSON the server expects, so
# names/passwords with quotes or backslashes are safe.
#
# Variables (from the egg): SERVER_PORT, MAX_CLIENTS, SERVER_NAME,
# SERVER_PASSWORD, PUBLIC (1/0), WHITELIST (1/0), OPTIONS (extra flags).

cd /home/container || exit 1

# JSON string body for a single-quoted value: escape \ first, then '.
esc() { printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e "s/'/\\\\'/g"; }

name="${SERVER_NAME:-A NightHowl Vintage Story Server}"
if [ -n "${SERVER_PASSWORD}" ]; then
    password="'$(esc "${SERVER_PASSWORD}")'"
else
    password="null"
fi
[ "${PUBLIC}" = "1" ] && advertise=true || advertise=false
# A dedicated server's default ("Default") only lets whitelisted players in,
# so the panel switch picks On or Off explicitly.
[ "${WHITELIST}" = "1" ] && whitelist="On" || whitelist="Off"

config="{ ServerName: '$(esc "${name}")', Password: ${password}, AdvertiseServer: ${advertise}, WhitelistMode: '${whitelist}', MaxClients: ${MAX_CLIENTS:-16}, Port: ${SERVER_PORT} }"

mkdir -p data/Mods

echo "[nighthowl] starting \"${name}\" on port ${SERVER_PORT} (public: ${advertise}, whitelist: ${whitelist}, password: $([ -n "${SERVER_PASSWORD}" ] && echo yes || echo no))"

# OPTIONS is intentionally unquoted so it can hold several flags.
# shellcheck disable=SC2086
exec ./VintagestoryServer --dataPath ./data --port="${SERVER_PORT}" --maxclients="${MAX_CLIENTS:-16}" \
    --withconfig "${config}" ${OPTIONS}
