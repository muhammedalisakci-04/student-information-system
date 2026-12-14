# Live demonstration

The demonstration uses a fictional student record in a dedicated Ubuntu lab environment. Run the commands from the repository root. The commands below use the default stack names. For an automated rehearsal in a separate temporary stack, run `bash docs/presentation/demo.sh`.

## Prepare the environment

- Verify that Docker Engine is running with `docker info`.
- Run `./scripts/start.sh` ahead of the presentation if you need to cache the images. Leave the database volume available for the persistence check.
- Confirm the use of a disposable demo database before running the manual commands. The example record uses ID `90226` and `ada.demo@example.com`.

## Start and inspect

```bash
./scripts/start.sh
./scripts/status.sh
docker exec sis-app sis --help
```

Show the app and database containers, their internal bridge, and the named volume. Explain that `start.sh` checks readiness before using the stack.

## Add, list and update

```bash
docker exec sis-app sis add --id 90226 --name Ada --surname Demo \
  --dept Computing --email ada.demo@example.com
docker exec sis-app sis list
docker exec sis-app sis update --id 90226 --dept Robotics
docker exec sis-app sis list
```

Find record `90226` in each listing. The second listing should show `Robotics` and the same email address.

## Check an unsuccessful write

```bash
docker exec sis-app sis add --id 90226 --name Ava --surname Duplicate \
  --dept Mathematics --email ava.demo@example.com
docker exec sis-app sis list
```

The duplicate ID command should return a nonzero exit code and report an error. The listing should still show Ada Demo in Robotics. Explain how transaction rollback preserves the previously committed row.

## Restart and verify persistence

```bash
./scripts/start.sh
./scripts/status.sh
./scripts/stop.sh
./scripts/start.sh
docker exec sis-app sis list
```

The repeated start should leave a single app and database pair. The stop and start cycle recreates the containers. Record `90226` should still be present because the database volume persists.

## Delete the demo record

```bash
docker exec sis-app sis delete --id 90226
docker exec sis-app sis list
./scripts/stop.sh
```

Confirm that ID `90226` is absent. Show the difference between stopping the stack and the destructive reset command. Use `./scripts/reset.sh --yes` only on a disposable stack whose database volume can be removed.

## Show test and release evidence

Open the GitHub Actions run for the version being demonstrated. Show the CTest and Docker shell integration steps and report the status the run displays. Open the Docker Hub tag page and show `v1.0` when it is available.

- [GitHub Actions](https://github.com/muhammedalisakci-04/student-information-system/actions)
- [Docker Hub tags](https://hub.docker.com/r/muhammedalisakci/sis-project-app/tags)
