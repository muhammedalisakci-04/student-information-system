# Student Information System

A C++ command-line project for managing student records. The Week 2 stack runs PostgreSQL and the CLI environment in separate Docker containers on an internal bridge network. A named volume keeps database data across container restarts and removal.

The CLI currently displays help. Startup verifies PostgreSQL connectivity from inside the application container. Student record commands are scheduled for Week 3.

## Repository layout

| Path | Purpose |
| --- | --- |
| `src/`, `include/sis/` | CLI implementation and headers |
| `CMakeLists.txt` | C++17 executable and libpqxx dependency configuration |
| `Dockerfile` | Ubuntu build and non-root runtime stages |
| `scripts/start.sh` | Starts PostgreSQL, waits for readiness, builds the CLI image and runs the two containers |
| `scripts/stop.sh` | Stops and removes the containers and network while keeping the database volume |
| `scripts/status.sh` | Shows container, network and volume state |
| `.env.example` | Optional local overrides for the stack |
| `docs/` | Weekly check-in notes |

## Development setup on Ubuntu

Use Ubuntu 24.04 LTS. Install Docker Engine using the official instructions and ensure your Ubuntu account can run Docker commands. [Install Docker Engine on Ubuntu](https://docs.docker.com/engine/install/ubuntu/) · [Docker Linux post-installation steps](https://docs.docker.com/engine/install/linux-postinstall/)

```bash
sudo apt update
sudo apt install git build-essential cmake pkg-config libpqxx-dev shellcheck
git --version
c++ --version
cmake --version
pkg-config --modversion libpqxx
docker version
docker run --rm hello-world
```

## Run the Docker stack

Run from the repository root on Ubuntu.

```bash
./scripts/start.sh
./scripts/status.sh
docker exec sis-app sis --help
./scripts/stop.sh
```

Run `./scripts/start.sh` again to check that the running containers are reused when the image is unchanged. The database is reachable inside `sis-network` and has no host port. The application container remains available for commands with `docker exec`. A connection check runs `SELECT 1` with the configured database credentials before the CLI help is displayed.

Run `bash tests/docker-smoke.sh` to check a test stack with separate container, network and volume names.

### Local settings

Copy `.env.example` to `.env` if you want to change a default. Write literal values after `=` without quotes. Exported shell variables take precedence. When `POSTGRES_PASSWORD` is blank, the first start generates a password in `.env.password.<stack>`. Keep that file if you plan to reuse the database volume. PostgreSQL uses the user, password and database settings when initializing an empty volume.

Use a different `SIS_STACK` to run a separate copy. The default is `sis`, giving `sis-postgres`, `sis-app`, `sis-network` and `sis-data`. The default local application tag is `sis-project-app:dev`. Startup mounts the volume at the data path declared by the official PostgreSQL image. The default `postgres:latest` tag can change major versions. Plan a PostgreSQL upgrade before moving an existing volume to a different major version.

### Docker Hub

The Week 2 application image is public for `linux/amd64`. The `v0.2.0` and `latest` tags resolve to the same image. [Docker Hub tags](https://hub.docker.com/r/muhammedalisakci/sis-project-app/tags)

```bash
docker pull muhammedalisakci/sis-project-app:v0.2.0
docker run --rm muhammedalisakci/sis-project-app:v0.2.0 --help
```

## Build the CLI without Docker

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
./build/sis --help
shellcheck scripts/*.sh
```

For a compiler-only check on a host without pkg-config and libpqxx, configure a separate build directory with `-DSIS_WITH_LIBPQXX=OFF`. The default Ubuntu build and Dockerfile enable the dependency.

## Git workflow

Use `main` for reviewed releases, `develop` for integration, and `feature/*` for task branches. Open PRs to `develop` and record a self-review in each PR. Track tasks through GitHub Issues and GitHub Projects, and record weekly progress in GitHub Wiki. See the [Week 1 GitHub setup guide](docs/week1/github-setup.md).

## References

- Course handout, *System Programming Term Project: Student Information System with Docker Containers*, sections 6–9.
- [Ubuntu libpqxx package](https://packages.ubuntu.com/en/source/noble/libpqxx)
- [CMake FindPkgConfig reference](https://cmake.org/cmake/help/latest/module/FindPkgConfig.html)
- [Dockerfile reference](https://docs.docker.com/reference/dockerfile/)
- [Docker internal bridge networks](https://docs.docker.com/reference/cli/docker/network/create/#network-internal-mode---internal)
- [PostgreSQL official image and data directory](https://github.com/docker-library/docs/blob/master/postgres/README.md#pgdata)
- [PostgreSQL readiness command](https://www.postgresql.org/docs/current/app-pg-isready.html)
- [MIT license text](https://opensource.org/license/mit)
