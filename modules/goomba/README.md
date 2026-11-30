# Goomba XI modules

Your own server changes, kept apart from the base server so `goomba update` never overwrites them.
`sudo goomba apply` copies this folder to `/opt/goomba/server/modules/goomba` and adds it, as the
line `goomba`, to the end of the base server's `modules/init.txt` (after the era modules listed in
`GOOMBA_ERA_MODULES`), so everything here loads last.

| Kind | Put it in | After a change |
| --- | --- | --- |
| Lua (scripts, overrides) | `lua/*.lua` | `sudo goomba apply && sudo goomba restart game` |
| C++ | `cpp/*.cpp` | `sudo goomba apply && sudo goomba build && sudo goomba restart game` |
| SQL (no `DROP TABLE`: it is re-imported on every update) | `sql/*.sql` | `sudo goomba apply && sudo goomba db-update && sudo goomba restart game` |

A Lua module overrides a function from LandSandBoat's `scripts/` and calls `super(...)` to keep the
original behaviour. `lua/welcome.lua` is a small working example; `lua/solo_trusts.lua`
(5 trusts, retail zone and battlefield rules, starter party on login, Geomancer/Rune Fencer/Dancer/Scholar trusts
blocked) is a larger one with options at the top. `lua/trust_shop.lua` adds the Trust Liaison NPC in
Lower Jeuno: every other trust LandSandBoat has (102) in tiers that open at job level 20, 30, 40,
50, 60, 70 and 75, bought with conquest points through menus. `lua/nation_ring_quest.lua` is a
quest, "A Small <Nation> Challenge" (e.g. "A Small Bastok Challenge"): an envoy beside the city gate guard in Southern San d'Oria, Bastok
Markets and Windurst Woods gives any citizen their nation's ring, whatever their race, for
defeating 10 monsters that give experience in each of the two areas outside the city. LandSandBoat's own modules
(`/opt/goomba/server/modules/custom`, `era`, `example`) are good references.

The **living world** (ambient town/field crowds), the **squad mates** (`!squad`) and the **bot players**
(`!bots`) come from the base server (xi-forever-offline-server), not from this overlay. Goomba controls
them from `/etc/goomba/goomba.conf` rather than by editing the base: `sudo goomba crowds on|off`
(and `crowds field on|off`) and `sudo goomba bots on|off|roster <n>|online <n>` (bots ship off). On
`goomba apply`, `bin/goomba` stamps the base modules' own `bots_config.lua` / `crowds_config.lua` from
those settings and comments the base's branded/novelty modules out of `init.txt` (`GOOMBA_PRUNE_MODULES`
in the conf). Squad mates are player-driven, so there is nothing to switch on. See `docs/features.md`.

`sql/accounts_login_tokens.sql` is the table behind the launcher's sign-in (see `patches/` at the
top of this repository); leave it in place.

Plain rates and switches (EXP rate, trusts, level cap...) are settings, not modules: change them
in `settings/main.lua` (or `map.lua`, `login.lua`) in this repo, then `sudo goomba apply &&
sudo goomba restart game`.
