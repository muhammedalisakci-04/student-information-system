# Student Information System manual

Run `./scripts/start.sh` from the project root. Use `./sis list` to list students on the selected stack. The `./sis` launcher accepts the same options as `docker exec sis-app sis` and reads the stack name from the environment or `.env`. The examples below show the full Docker commands on the default stack.

| Operation | Command |
| --- | --- |
| Add a student | `docker exec sis-app sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@example.edu` |
| List students | `docker exec sis-app sis list` |
| Update a student | `docker exec sis-app sis update --id 1001 --dept "Software Engineering" --email ali.updated@example.edu` |
| Delete a student | `docker exec sis-app sis delete --id 1001` |
| Display command help | `docker exec sis-app sis --help` |

Supply a positive integer ID and each data field on `add`. IDs and email addresses must be unique. Supply the ID and at least one change on `update`. Wrap names or departments containing spaces in quotes. The list uses tab-separated columns in ascending ID order. Redirect standard output to save the list. Treat the resulting file as student data.

```bash
docker exec sis-app sis list > students.tsv
```

## Exit status

| Status | Meaning |
| --- | --- |
| 0 | Command completed. |
| 1 | Database or other runtime error. |
| 2 | Invalid arguments or values. |
| 3 | The supplied ID does not identify a student for update or deletion. |
| 4 | An existing ID or email conflicts with the requested change. |

Operational diagnostics go to standard error. PostgreSQL changes are committed only after successful writes. A failed duplicate update preserves the previous student record.

## Stack controls

| Script | Result |
| --- | --- |
| `./scripts/start.sh` | Creates the internal bridge and volume if absent, waits for PostgreSQL, builds and starts the app and initializes its schema. |
| `./scripts/status.sh` | Shows both containers, the bridge and the named volume. |
| `./scripts/stop.sh` | Stops and removes the containers and bridge. The database volume is preserved. |
| `./scripts/reset.sh` | Confirms before removing the stack and deleting its database volume. |
| `./scripts/reset.sh --yes` | Confirms the same data removal explicitly for a batch or test run. |
| `./scripts/push.sh` | Builds and publishes the public version tag and `latest` using the existing Docker login. |

## Troubleshooting

- If the Docker daemon is unavailable, check `docker version` and your Docker permissions.
- If PostgreSQL is slow, inspect `docker logs sis-postgres` and raise `SIS_DB_WAIT_SECONDS` for the next start if necessary.
- If authentication fails with an existing volume, restore the original credentials and generated password file before starting. Reset the stack only when you intend to erase that database.
- If a record conflicts, run `list` to find the existing ID or email and choose whether to update it.

[Installation and configuration](INSTALL.md) · [Week 3 verification](docs/week3/check-in.md)
