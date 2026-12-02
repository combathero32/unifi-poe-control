#!/bin/sh

# UniFi Controller Configuration
URL="<unifi-controller-url>"
USER="<unifi-username>"
PASS="<unifi-password>"
SITE="default"

# Target UniFi Switch
MAC="<switch-mac-address>"
PORTS="[1,2,3]"  # JSON array of switch ports

# PoE mode: off or auto (default)
[ "$1" = "off" ] && MODE=off || MODE=auto

# Temporary cookie jar
CJ="/tmp/unifi.cj"

# Authenticate
curl -sk -c "$CJ" -H 'Content-Type: application/json' \
  -d "{\"username\":\"$USER\",\"password\":\"$PASS\"}" \
  "$URL/api/login" >/dev/null

# Retrieve switch information
DEV=$(curl -sk -b "$CJ" "$URL/api/s/$SITE/stat/device" \
  | jq -c --arg m "$MAC" '.data[] | select(.mac==$m)')

ID=$(echo "$DEV" | jq -r '._id')

# Update PoE configuration
NEW=$(echo "$DEV" | jq -c --argjson ports "$PORTS" --arg m "$MODE" '
  (.port_overrides // []) as $ov
  | reduce $ports[] as $p ($ov;
      if any(.[]; .port_idx==$p)
      then map(if .port_idx==$p then .poe_mode=$m else . end)
      else . + [{port_idx:$p, poe_mode:$m}] end)')

# Apply changes
curl -sk -b "$CJ" -X PUT -H 'Content-Type: application/json' \
  -d "{\"port_overrides\":$NEW}" \
  "$URL/api/s/$SITE/rest/device/$ID" >/dev/null

# Clean up
rm -f "$CJ"
