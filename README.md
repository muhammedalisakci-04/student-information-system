# Student Information System

The Student Information System is a C++17 command-line application that manages student records in PostgreSQL through libpqxx. It supports adding, listing, editing and deleting records. Each database operation runs in a transaction, and a failed write leaves existing data intact.

The CLI runs as a non-root user in an Ubuntu-based container. A separate official PostgreSQL container stores data in a named Docker volume. The two containers communicate over an internal Docker bridge, with no database port exposed on the host. Bash scripts manage the stack.

## Quick start

Use Ubuntu 24.04 with Docker Engine. See the [installation guide](INSTALL.md) for prerequisites and Linux setup.

```bash
./scripts/start.sh
docker exec sis-app sis add --id 1001 --name Ali --surname Yilmaz --dept CSE --email ali@example.edu
docker exec sis-app sis list
docker exec sis-app sis update --id 1001 --email ali.updated@example.edu
docker exec sis-app sis delete --id 1001
./scripts/status.sh
./scripts/stop.sh
```

The default stack name is `sis`. The named volume survives `stop.sh`, and a second `start.sh` can reuse the existing containers. Use `./scripts/reset.sh --yes` only to erase the selected stack's database. See the [user manual](MANUAL.md).

## Test commands

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
shellcheck scripts/*.sh tests/*.sh
bash tests/docker-smoke.sh
bash tests/cli-integration.sh
```

The unit cases cover validation and numeric boundaries. The Docker suites check network isolation, repeated startup, persistence, CRUD, and rollback after a failed update. [GitHub Actions](https://github.com/muhammedalisakci-04/student-information-system/actions)

## Docker Hub

The application repository uses the `v1.0` and `latest` release tags on Docker Hub. The CLI help works as a standalone container. To use the database commands, start the two-container stack above. [Public image tags](https://hub.docker.com/r/muhammedalisakci/sis-project-app/tags)

```bash
docker pull muhammedalisakci/sis-project-app:v1.0
docker run --rm --network none muhammedalisakci/sis-project-app:v1.0 --help
```

## Project materials

| Material | Location |
| --- | --- |
| Installation and configuration | [INSTALL.md](INSTALL.md) |
| CLI reference and troubleshooting | [MANUAL.md](MANUAL.md) |
| Weekly records | [Week 1](docs/week1/check-in.md), [Week 2](docs/week2/check-in.md), [Week 3](docs/week3/check-in.md) |
| Presentation and live demo | [Presentation materials](docs/presentation/) |
| Tasks and progress | [Final milestone](https://github.com/muhammedalisakci-04/student-information-system/milestone/3), [Project board](https://github.com/users/muhammedalisakci-04/projects/1/views/1), [Wiki](https://github.com/muhammedalisakci-04/student-information-system/wiki) |

Feature changes go through pull requests to `develop`. Reviewed releases go through a pull request to `main`.

## References

- [Docker Engine on Ubuntu](https://docs.docker.com/engine/install/ubuntu/)
- [Docker internal bridge networks](https://docs.docker.com/reference/cli/docker/network/create/#network-internal-mode---internal)
- [Official PostgreSQL image and data directory](https://github.com/docker-library/docs/blob/master/postgres/README.md#pgdata)
- [PostgreSQL pg_isready](https://www.postgresql.org/docs/current/app-pg-isready.html)
- [libpqxx reference](https://libpqxx.readthedocs.io/)
