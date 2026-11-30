# Updating Goomba XI

Goomba XI runs a base server — [xi-forever-offline-server](https://github.com/Hurami89/xi-forever-offline-server) by default, a Phoenix fork (Phoenix is itself a 75-era fork of LandSandBoat) — at one pinned commit, `LSB_REF` in `/etc/goomba/goomba.conf`. Nothing changes until you move that pin, so the server never updates itself by surprise. For a preservation server, updating rarely is fine: do it for fixes you want, not on a schedule.

## Updating this repository's settings and modules

```bash
sudo goomba update
```

`update` first pulls this repository, then rebuilds and restarts. If `LSB_REF` didn't change, the build is quick (ccache) and the database step is a no-op.

## The base server: xi-forever-offline-server, Phoenix, or LandSandBoat

Goomba XI builds on **xi-forever-offline-server** (`https://github.com/Hurami89/xi-forever-offline-server`) out of the box, set by `LSB_REPO` and `LSB_REF` in `/etc/goomba/goomba.conf`. It is a Phoenix fork (Phoenix is a 75-era LandSandBoat fork) that adds the **squad** and **bot-player** systems and a living world, and already ships era accuracy and the launcher's launch-token sign-in — so `goomba apply` skips the launch-token patch automatically and `GOOMBA_ERA_MODULES` is left empty (the base's own `modules/init.txt` handles the era). `goomba apply` also comments the base's branded/novelty modules out of `init.txt` (`GOOMBA_PRUNE_MODULES`) and stamps the squad/bot/crowd config from `GOOMBA_BOTS*` / `GOOMBA_CROWDS*`.

To run **stock Phoenix** instead (no squads or bots in the base), set `LSB_REPO="https://github.com/phoenixffxi/Phoenix"` and a Phoenix `LSB_REF`; `GOOMBA_PRUNE_MODULES` can then be emptied (Phoenix has none of that content). To run plain upstream LandSandBoat instead, set in `/etc/goomba/goomba.conf` (and in `config/goomba.conf.example` so the next install matches):

```bash
LSB_REPO="https://github.com/LandSandBoat/server"
LSB_REF="<a LandSandBoat commit>"
GOOMBA_ERA_MODULES="era/sql/wotg era/sql/abyssea era/sql/soa era/sql/rov era/data era/data/abyssea/advanced_job_quest era/lua goomba_era/data/abyssea_cop_level_caps goomba_era/data/abyssea_mazurka"
```

then `sudo goomba update`. On upstream LandSandBoat the launch-token patch is applied from `patches/` (it detects the base doesn't already have it), and the era modules above turn the era accuracy on. Switching base servers reclones `/opt/goomba/server`, so **snapshot the VM first** (below) and expect a full rebuild.

## Moving to a newer base commit

1. **Pick a commit.** Look at your base repo's commits (xi-forever-offline-server by default) and choose a recent commit whose checks are green. Copy its full hash.
2. **Snapshot the VM** in Proxmox (VM → Snapshots → Take Snapshot). It's the fastest way back.
3. **Set the pin** in `/etc/goomba/goomba.conf`, and in `config/goomba.conf.example` in this repository so the next install uses it too:

   ```bash
   LSB_REF="<new commit hash>"
   ```

4. **Update:**

   ```bash
   sudo goomba update
   ```

   It fetches the new source, re-applies the settings, modules and `patches/`, rebuilds, stops the game, **backs up both databases**, applies new SQL and migrations, and starts the game again. Players are disconnected for the database step only (a minute or two).

5. **Regenerate the era zone patches** from the new checkout (they replace whole lists, so they must match it):

   ```bash
   sudo apt install -y python3-yaml
   cd /opt/goomba-xi-server
   sudo python3 tools/gen-era-zone-patches.py /opt/goomba/server
   sudo goomba apply && sudo goomba restart game
   sudo git add -A modules/goomba_era config/goomba.conf.example
   sudo git commit -m "LandSandBoat <short hash>"
   ```

   The living world, squads and bot players come from the base server, so their data comes with the update — nothing to regenerate here. `goomba apply` re-stamps the squad/bot/crowd config and re-applies `GOOMBA_PRUNE_MODULES`.

6. **Check:** `goomba status`, log in, zone a few times. Rebuild the website too (`sudo goomba web-update`) so its game tables (experience, item stats, ferries) come from the new data.

### If the client version changed

LandSandBoat follows the retail client. When `CLIENT_VER` in `/opt/goomba/server/settings/default/login.lua` changes, players' clients must match: patch your Windows client build with PlayOnline, rebuild the client and publish a new manifest (launcher README, step 2) **before** updating the server. Until then you can keep the old value by adding `CLIENT_VER = '<old value>'` to `settings/login.lua`.

### If the launch-token patch doesn't apply

On the Phoenix-based base this patch is skipped (the base already has launch-token sign-in), so this only comes up on upstream LandSandBoat. `update` stops with `0001-launch-token-login.patch doesn't apply` when LandSandBoat changed the login code. Nothing has been rebuilt at that point; the running servers keep working.

- **Quick way back:** put `LSB_REF` back to the commit `goomba version` shows and run `sudo goomba update`.
- **Refresh the patch:** the change is small (about 100 lines in `src/login/auth_session.cpp`, `auth_session.h` and `otp_helpers.h`, each marked `[Goomba] Launch token`). In a LandSandBoat checkout at the new commit, make the same edits, then:

  ```bash
  git diff > /opt/goomba-xi-server/patches/0001-launch-token-login.patch
  ```

  Commit it to this repository and run `sudo goomba update` again. If LandSandBoat itself ever adds launch tokens, delete the patch.

### If the build fails

The error is at the end of the output. `sudo goomba build` rebuilds without the other steps. If the new commit simply doesn't build, go back to the previous `LSB_REF` (or restore the Proxmox snapshot) and pick a newer commit later.

### If the database update fails

The backup taken a moment before is in `/opt/goomba/backups`. Restore it with `sudo goomba restore xidb-<date>.sql.gz` after going back to the previous `LSB_REF`.

## Carrying your own source changes

For a one-off C++ or core Lua change, add another numbered file to `patches/` (`0002-my-change.patch`, made with `git diff` in a LandSandBoat checkout). For many changes, fork `LandSandBoat/server`, set `LSB_REPO` to your fork and `LSB_REF` to your branch or commit; the patches still apply on top.

## Updating the website and the launcher

- Website: push to `goomba-xi-web`, then `sudo goomba web-update`.
- Launcher: bump `version` in its `package.json`, tag `v<version>`, and copy the new installers to the file server (launcher README, step 3). Installed launchers keep working; players get the new one from the website.
