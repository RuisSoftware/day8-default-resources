# Working on Day8

## Branches
| Branch | What it holds | Update channel |
|---|---|---|
| **`main`** | All work lands here, in small commits. | **development**: servers with `day8_channel development` and players who chose "Development updates" |
| **`stable`** | Only tested releases, each tagged `vX.Y.Z`. | **stable**: everyone, by default |

The channel names say what a server owner gets. `development` is clearer to them than `main`.

## Roadmap and issues
- **Issues are the backlog.** Every bug, idea and task is an issue with three labels:
  - an area: `area: core`, `area: launcher`, `area: lua-api`, `area: content`, `area: nui`, ...
  - a type: `type: bug`, `type: feature`, `type: task`
  - a priority: `priority: high`, `medium` or `low`
  - Waiting on something else: `status: blocked`.
- **A milestone is a release**, for example *Day8Core 0.7*. Every issue that should be in it gets that milestone. The milestones together are the roadmap (see `docs/ROADMAP.md` in day8-core).
- **Commits refer to their issue:** `Fixes #12` closes it when the commit reaches `main` on GitHub.
- Questions and help go to the [Day8 forum](https://day8.steelhullstudio.nl/forum/), not the issue tracker.

## Releasing
1. All issues in the milestone are closed, or moved to the next milestone.
2. Tests pass, and the build runs on the dev servers through the development channel.
3. Move `stable` to the tested commit of `main` (fast-forward) and tag it `vX.Y.Z`.
4. Publish to the stable channel:
   - Day8Core: `scripts/publish_mod.sh promote X.Y.Z`
   - launcher: `scripts/publish_site.sh stable`
5. Close the milestone.

## Database
Every resource that keeps data in a database ships its own schema, so a new server gets every table without importing anything by hand. This is the same rule ORP follows (day8-outpost-roleplay CONTRIBUTING.md, "Database").
- **One schema per resource:** `sql/<resource>.sql`. Later changes go in new numbered files (`sql/<resource>-002.sql`, `-003.sql`, ...). Never edit a file that has already been released.
- **Idempotent:** `CREATE TABLE IF NOT EXISTS`, and only safe `ALTER` steps in the numbered files, so the files can run on a new server at any time.
- **MariaDB 10.5+ / MySQL 8,** `utf8mb4` and InnoDB. Table names start with the resource's prefix (`d8_<name>_...`). `d8_migrations` is reserved for d8-mysql.
- **`CHECK` constraints** on money and counts that may never go below 0.
- **Applied by d8-mysql** at start: the `sql/` files of every ensured resource, in ensure order and then file order. What ran is recorded in `d8_migrations` (resource, file, checksum, applied_at).
  - A file that fails stops that resource, with a clear log line.
  - An already-applied file whose checksum changed gives a warning and is never run again silently.
- **Credentials** live only in `day8.secrets.cfg` (`day8_db`). They never go in git, `config.lua`, logs or chat.
- **Steel Hull's own servers** use MariaDB on steelhull (the `shs-mariadb` service, reachable from the Pterodactyl network on 172.18.0.1:3306). Each server gets its own database and user (`<name>@'172.18.%'`, rights only on its own database), never a shared one.
- **Until the database layer exists** (Day8Core #41, d8-mysql #2), resources keep their data in Day8's own storage (`SetResourceKvp`, `SetPlayerData`) with the same field names as the SQL columns, so switching later changes nothing else.
