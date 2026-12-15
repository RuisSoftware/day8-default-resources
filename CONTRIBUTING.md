# Contributing to the Day8 default resources

- **Questions and help** go to the [Day8 forum](https://day8.steelhullstudio.nl/forum/).
- **Bugs and ideas** go to the issue tracker, with the resource name and version, your Day8Core version and the relevant server log lines.
- **Pull requests** are welcome: these resources are MIT licensed, and your contribution is under the same licence. Keep them small, configurable through `config.lua`, and free of compiled code.
- **Branches:** `main` holds the newest work; `stable` holds tested releases, each tagged `vX.Y.Z`.
- **Names:** official resources use the prefix `d8-`.

## Database
Every resource that keeps data in a database ships its own schema, so a new server gets every table without importing anything by hand.
- **One schema per resource:** `sql/<resource>.sql`. Later changes go in new numbered files (`sql/<resource>-002.sql`, `-003.sql`, ...). Never edit a file that has already been released.
- **Idempotent:** `CREATE TABLE IF NOT EXISTS`, and only safe `ALTER` steps in the numbered files, so the files can run on a new server at any time.
- **MariaDB 10.5+ / MySQL 8,** `utf8mb4` and InnoDB. Table names start with the resource's prefix (`d8_<name>_...`). `d8_migrations` is reserved for d8-mysql.
- **`CHECK` constraints** on money and counts that may never go below 0.
- **Applied by d8-mysql** at start: the `sql/` files of every ensured resource, in ensure order and then file order. What ran is recorded in `d8_migrations` (resource, file, checksum, applied_at).
  - A file that fails stops that resource, with a clear log line.
  - An already-applied file whose checksum changed gives a warning and is never run again silently.
- **Credentials** live only in `day8.secrets.cfg` (`day8_db`). They never go in git, `config.lua`, logs or chat.
- **Until the database layer exists** (Day8Core #41, d8-mysql #2), resources keep their data in Day8's own storage (`SetResourceKvp`, `SetPlayerData`) with the same field names as the SQL columns, so switching later changes nothing else.
