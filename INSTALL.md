# Installation

Use Ubuntu 24.04 on an amd64 host or virtual machine. Docker Engine and the Docker CLI run the stack. Bash and `flock` are included in a typical Ubuntu installation. Follow Docker's official guide to install and start the Engine and configure permissions for your Ubuntu user. [Docker Engine on Ubuntu](https://docs.docker.com/engine/install/ubuntu/) · [Docker post-installation steps](https://docs.docker.com/engine/install/linux-postinstall/)

```bash
docker version
git clone https://github.com/muhammedalisakci-04/student-information-system.git
cd student-information-system
./scripts/start.sh
./scripts/status.sh
docker exec sis-app sis list
```

The first start downloads the official PostgreSQL and Ubuntu images and builds the application image. Wait for the database connection and the CLI help before running commands. If an extracted ZIP did not preserve executable permissions, run `chmod +x sis scripts/*.sh` from the project root before starting.

## Local configuration

Copy `.env.example` to `.env` to change the default values. Enter literal values after `=`. Exported shell variables take precedence.

| Setting | Default and purpose |
| --- | --- |
| `SIS_STACK` | `sis`. Prefix for the app and database containers, bridge and volume. |
| `SIS_IMAGE` | `sis-project-app:dev`. Local Docker build tag. |
| `POSTGRES_IMAGE` | `postgres:latest`. Use an official PostgreSQL image. |
| `POSTGRES_USER` and `POSTGRES_DB` | `sis`. Used when creating a new database. |
| `POSTGRES_PASSWORD` | Blank generates a local password in `.env.password.<stack>`. Keep the file private. |
| `SIS_DB_WAIT_SECONDS` | `300`. Maximum wait in seconds for the database to accept connections. Startup continues as soon as PostgreSQL is ready. |

A PostgreSQL volume retains the database version and credentials used at initialization. Keep the password file and use the same PostgreSQL major version when reusing a volume. Plan a PostgreSQL upgrade before changing the major version on existing data.

## Native build and test tools

Install native development packages to compile outside the application container and run the test suites.

```bash
sudo apt update
sudo apt install git build-essential cmake pkg-config libpqxx-dev shellcheck
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
./build/sis --help
```

The native binary uses the standard libpq connection environment. The default Docker stack keeps PostgreSQL on the internal Docker bridge, so use `docker exec sis-app sis ...` for that database.

## Publish the application

Run `docker login` with an account that can publish to the Docker Hub namespace, then run `./scripts/push.sh`. The default repository is `muhammedalisakci/sis-project-app` and the version tag is `v1.0`. The script pushes the same build under the version tag and `latest`. [Public image tags](https://hub.docker.com/r/muhammedalisakci/sis-project-app/tags)
