# Week 2 check-in

The Week 2 check-in is on 9 December 2026. The stack uses the official PostgreSQL image and a custom Ubuntu-based C++ image. The Bash scripts manage an internal bridge network and retain data in a named Docker volume.

## Demo sequence

```bash
shellcheck scripts/*.sh
./scripts/start.sh
./scripts/start.sh
./scripts/status.sh
docker exec sis-app psql -X -w -tA -c 'SELECT 1'
./scripts/stop.sh
./scripts/status.sh
```

On a running stack, status lists both containers, the internal bridge and the named volume. After stopping the stack, status lists the retained volume. To verify persistence, insert a marker into a test table in a separate demo stack, stop and restart the stack, and query the marker again.

`bash tests/docker-smoke.sh` runs the Docker lifecycle and persistence check on a dedicated stack.

## Project activity

The [Week 2 milestone](https://github.com/muhammedalisakci-04/student-information-system/milestone/2) tracks the runtime image, startup, shutdown and status, and the first publication. The [project board](https://github.com/users/muhammedalisakci-04/projects/1/views/1) tracks the current work.

The initial image tag is `muhammedalisakci/sis-project-app:v0.2.0`. [Docker Hub tags](https://hub.docker.com/r/muhammedalisakci/sis-project-app/tags)

Student CRUD, transaction handling, the final test suite and CI are scheduled for Week 3.
