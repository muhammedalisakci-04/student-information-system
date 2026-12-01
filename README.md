# Student Information System

A C++ command-line application for managing student records. The planned system runs the CLI and PostgreSQL in separate Docker containers connected by a private bridge network. PostgreSQL will store student IDs, names, surnames, departments and email addresses. Bash scripts manage the container lifecycle.

The Week 1 starter provides C++17 source, CMake configuration, an Ubuntu Dockerfile and start/stop script skeletons. The CLI currently displays help. The [activity report](docs/week1/check-in.md) records the completed checks and remaining verification.

## Repository layout

| Path | Purpose |
| --- | --- |
| `src/`, `include/sis/` | CLI implementation and headers |
| `CMakeLists.txt` | C++17 executable and libpqxx dependency configuration |
| `Dockerfile` | Ubuntu-based image for the CLI |
| `scripts/start.sh` | Checks Docker, builds the image and runs the CLI in a temporary container |
| `scripts/stop.sh` | Documents the temporary container lifecycle for Week 1 |
| `docs/week1/` | Check-in report, board plan, issue and PR drafts, and publishing instructions |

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

## Build and check the CLI

Run from the repository root on Ubuntu.

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
./build/sis --help

bash -n scripts/start.sh
bash -n scripts/stop.sh
shellcheck scripts/start.sh scripts/stop.sh
./scripts/start.sh --help
./scripts/stop.sh
```

The local image tag defaults to `sis-project-app:dev`. Set `SIS_IMAGE` to override it. The temporary CLI container uses `--rm` so Docker removes it after exit. If a ZIP extractor drops executable permissions, restore them with `chmod +x scripts/start.sh scripts/stop.sh`.

For a compiler-only check on a host without pkg-config and libpqxx, configure a separate build directory with `-DSIS_WITH_LIBPQXX=OFF`. The default Ubuntu build and Dockerfile enable the dependency.

## Git workflow

Use `main` for reviewed releases, `develop` for integration, and `feature/*` for task branches. Open PRs to `develop` and record a self-review in each PR. Track tasks through GitHub Issues and GitHub Projects, and record weekly progress in GitHub Wiki. See the [Week 1 GitHub setup guide](docs/week1/github-setup.md).

## References

- Course handout, *System Programming Term Project: Student Information System with Docker Containers*, sections 6–9.
- [Ubuntu libpqxx package](https://packages.ubuntu.com/en/source/noble/libpqxx)
- [CMake FindPkgConfig reference](https://cmake.org/cmake/help/latest/module/FindPkgConfig.html)
- [Dockerfile reference](https://docs.docker.com/reference/dockerfile/)
- [MIT license text](https://opensource.org/license/mit)
