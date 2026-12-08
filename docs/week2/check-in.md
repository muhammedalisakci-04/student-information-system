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

## Verification

- Ubuntu 24.04 release build passed with CMake 3.28.3, GCC 13.3 and libpqxx 7.8.1. The CLI returned help successfully and rejected an unsupported option with exit status 2.
- Bash syntax checks and `shellcheck scripts/*.sh` passed. Configuration checks covered CRLF files, shell overrides, literal values and unknown keys.
- The Ubuntu runner passed the full lifecycle on the default official PostgreSQL image and ran `tests/docker-smoke.sh`. Two start calls reused both container IDs. The application reached PostgreSQL on the internal bridge, with no database port published to the host. An inserted marker survived stop and restart. The check also verified non-root execution, bad-credential handling and cleanup after a failed first start. [Ubuntu Docker run](https://github.com/muhammedalisakci-04/student-information-system/actions/runs/47904678230)
- A focused mock verified the named-volume mount for both official PostgreSQL data paths, including the older PostgreSQL 17 path.

## Project activity

The [Week 2 milestone](https://github.com/muhammedalisakci-04/student-information-system/milestone/2) tracks the runtime image, startup, shutdown and status, and the first publication. The [project board](https://github.com/users/muhammedalisakci-04/projects/1/views/1) tracks the current work. The [Week 2 Wiki note](https://github.com/muhammedalisakci-04/student-information-system/wiki/Week-2-progress) is publicly available.

The runtime image, startup, and shutdown changes are integrated into `develop`. Each PR contains its verification results and a self-review checklist. [Application image](https://github.com/muhammedalisakci-04/student-information-system/pull/10) · [Stack startup](https://github.com/muhammedalisakci-04/student-information-system/pull/12) · [Stop and status](https://github.com/muhammedalisakci-04/student-information-system/pull/11) · [Smoke check and documentation](https://github.com/muhammedalisakci-04/student-information-system/pull/13)

The Ubuntu application image was published on 8 December 2026 as `muhammedalisakci/sis-project-app:v0.2.0` and `muhammedalisakci/sis-project-app:latest`. Anonymous registry access was verified for both tags. They resolve to the same `linux/amd64` image with digest `sha256:4d8cc2decc5526cdd672b9db36a42cc9ee6651d8608d0b0d9197984c1fcef622`. [Docker Hub tags](https://hub.docker.com/r/muhammedalisakci/sis-project-app/tags)

Student CRUD, transaction handling, the final test suite and CI are scheduled for Week 3.
