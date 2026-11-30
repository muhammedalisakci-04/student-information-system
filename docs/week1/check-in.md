# Week 1 activity report

- **Course** System Programming
- **Project** Student Information System with Docker Containers
- **Scheduled project week** 25 November–1 December 2026
- **Scheduled check-in** 2 December 2026
- **Date of this record** 30 November 2026

| Week 1 requirement | Status and evidence |
| --- | --- |
| GitHub repository with `main` and `develop` | The repository is private and was initialized under the official school GitHub account. The two starter branches and both feature branches are available. [Repository](https://github.com/muhammedalisakci-04/student-information-system) · [Branches](https://github.com/muhammedalisakci-04/student-information-system/branches) |
| Minimum of 5 commits | The two Week 1 PRs exceed the minimum. The work was prepared with Codex and uses the actual work date. |
| Minimum of 3 issues and 2 PRs | Issues [#1](https://github.com/muhammedalisakci-04/student-information-system/issues/1), [#2](https://github.com/muhammedalisakci-04/student-information-system/issues/2) and [#3](https://github.com/muhammedalisakci-04/student-information-system/issues/3) track Week 1 work. PRs [#4](https://github.com/muhammedalisakci-04/student-information-system/pull/4) and [#5](https://github.com/muhammedalisakci-04/student-information-system/pull/5) target `develop` and are open for the student's self-review. |
| GitHub Projects plan | The board has three Week 1 issues and six planned items for Weeks 2 and 3. The three milestones use the corrected 2026 course dates. The issues and PRs are assigned to the Week 1 milestone. [Project board](https://github.com/users/muhammedalisakci-04/projects/1) · [Milestones](https://github.com/muhammedalisakci-04/student-information-system/milestones) |
| Weekly progress note | This report is in the planning PR. The current GitHub plan requires a public repository or a plan upgrade to enable Wiki access on this repository. |
| Initial README, LICENSE and .gitignore | Included in the planning PR, with Ubuntu setup commands, a CMake build guide and an MIT license. |
| Docker Hub account with school email | The student supplied a Docker Home screenshot showing an active session as `muhammedalisakci`. Confirmation of the official school email is pending. The first image is planned for Week 2. |
| Ubuntu, Docker, C++ compiler and libpqxx ready | The local `SIS Week 1 Ubuntu` VirtualBox machine is configured. The libpqxx-enabled Release build and a Docker container smoke check passed locally. The GitHub Ubuntu 24.04 run also passed. [Verification run](https://github.com/muhammedalisakci-04/student-information-system/actions/runs/46477558400) |
| Dockerfile and Bash skeletons | The scaffolding PR includes an Ubuntu-based Dockerfile, `start.sh` and `stop.sh`. Both scripts use LF and executable Git modes. Bash syntax and ShellCheck passed. The image built and the CLI help ran twice through `start.sh`. Both temporary containers were removed and the `stop.sh` scaffold exited successfully. |
| Docker Compose restriction | The source package contains no Compose file. |

## Build and CLI checks

The Windows Release build passed with `SIS_WITH_LIBPQXX=OFF`. Running without arguments, with `--help`, and with `-h` displayed usage and returned 0. An unknown command and an extra argument returned 2 with an error message.

The local Ubuntu 24.04.5 LTS virtual machine used GCC 13.3.0, CMake 3.28.3, libpqxx 7.8.1, Docker 29.1.3 and ShellCheck 0.9.0. The Release build, help output, Bash syntax and ShellCheck passed. `docker run --rm hello-world` completed successfully.

The Ubuntu 24.04.5 LTS hosted run used GCC 13.3.0, CMake 3.31.6, libpqxx 7.8.1, Docker 28.0.4 and ShellCheck 0.9.0. It verified the native build and the Docker image from the Week 1 scaffold. [Verification job](https://github.com/muhammedalisakci-04/student-information-system/actions/runs/46477558400/job/142055716400)

## Next scheduled work

Week 2 covers the official PostgreSQL container, private bridge network, named volume, database readiness, orchestration scripts, environment configuration and the first Docker Hub image. Week 3 covers database connections and transactions, student CRUD, tests, CI and the final documentation.
