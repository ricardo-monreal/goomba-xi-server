#!/usr/bin/env bash
# Regenerate the bot-players data files in modules/goomba/lua/ from the server's own item,
# recipe and fishing tables, plus the bundled HorizonXI market prices (tools/crowds/data/
# ah_prices.json). Run after a `goomba update` so the data matches the base-server version.
#   bash tools/crowds/gen-bots-data.sh [SERVER_DIR]      (default /opt/goomba/server)
#
# Produces: bots_gear_data.lua, bots_craft_data.lua, bots_trade_names.lua
# The bot players run without these (gear/craft/trade simply stay off until they exist);
# they are generated here only so those extras are ready on first build.
set -Eeuo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
SERVER="${1:-/opt/goomba/server}"
LUA="$REPO/modules/goomba/lua"
KIT="$HERE/data"
[[ -f "$SERVER/sql/item_equipment.sql" ]] || { echo "No base-server tree at $SERVER (pass it as the first argument)." >&2; exit 1; }
[[ -f "$KIT/ah_prices.json" ]] || { echo "Missing $KIT/ah_prices.json (HorizonXI market prices)." >&2; exit 1; }
echo "==> bots_gear_data.lua"
python3 -I "$HERE/build_bots_gear.py"  --server "$SERVER" --kit "$KIT" --lua "$LUA"
echo "==> bots_craft_data.lua"
python3 -I "$HERE/build_bots_craft.py" --server "$SERVER" --kit "$KIT" --out "$LUA/bots_craft_data.lua"
echo "==> bots_trade_names.lua (from bots_craft_data.lua)"
python3 -I "$HERE/build_trade_names.py" --server "$SERVER" --lua "$LUA"
echo "Done. Then: sudo goomba apply && sudo goomba restart game"
