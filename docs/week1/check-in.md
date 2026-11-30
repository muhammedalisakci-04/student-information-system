# Week 1 activity report

- **Course** System Programming
- **Project** Student Information System with Docker Containers
- **Scheduled project week** 25 November–1 December 2025
- **Scheduled check-in** 2 December 2025
- **Date of this record** 30 November 2026

| Week 1 requirement | Status and evidence |
| --- | --- |
| GitHub repository with `main` and `develop` | The repository is private and was initialized under the official school GitHub account. The two starter branches and both feature branches are available. [Repository](https://github.com/muhammedalisakci-04/student-information-system) · [Branches](https://github.com/muhammedalisakci-04/student-information-system/branches) |
| Minimum of 5 commits | Six starter commits were published across the two PRs. The check-in update is a separate documentation commit. The work was prepared with Codex and records the actual work date. |
| Minimum of 3 issues and 2 PRs | Issues [#1](https://github.com/muhammedalisakci-04/student-information-system/issues/1), [#2](https://github.com/muhammedalisakci-04/student-information-system/issues/2) and [#3](https://github.com/muhammedalisakci-04/student-information-system/issues/3) track Week 1 work. PRs [#4](https://github.com/muhammedalisakci-04/student-information-system/pull/4) and [#5](https://github.com/muhammedalisakci-04/student-information-system/pull/5) target `develop` and are open for the student's self-review. |
| GitHub Projects plan | The board shows the three Week 1 issues in In Progress and six planned items in Todo. The three milestones use the original course dates. The issues and PRs are assigned to the Week 1 milestone. [Project board](https://github.com/users/muhammedalisakci-04/projects/1) · [Milestones](https://github.com/muhammedalisakci-04/student-information-system/milestones) |
| Weekly progress note | This report is in the planning PR. The current GitHub plan requires a public repository or a plan upgrade to enable Wiki access on this repository. |
| Initial README, LICENSE and .gitignore | Included in the planning PR, with Ubuntu setup commands, a CMake build guide and an MIT license. |
| Docker Hub account with school email | School-email verification is pending. Access to Docker Hub was declined for this session. |
| Ubuntu, Docker, C++ compiler and libpqxx ready | The C++17 starter built on Windows with CMake and MSVC using `SIS_WITH_LIBPQXX=OFF`. The Ubuntu toolchain, Docker Engine and the libpqxx-enabled build still need verification. |
| Dockerfile and Bash skeletons | The scaffolding PR includes an Ubuntu-based Dockerfile, `start.sh` and `stop.sh`. Both scripts use LF line endings and executable Git modes. Bash execution is pending and the ShellCheck download was declined. |

## Local build and CLI checks

The Windows Release build succeeded. Running the CLI without arguments, with `--help`, and with `-h` displayed usage and returned 0. An unknown command and an extra argument returned 2 with an error message. The Ubuntu CMake build is configured to resolve libpqxx through pkg-config.

## Next scheduled work

Week 2 covers the official PostgreSQL container, private bridge network, named volume, database readiness, orchestration scripts, environment configuration and the first Docker Hub image. Week 3 covers database connections and transactions, student CRUD, tests, CI and the final documentation.
