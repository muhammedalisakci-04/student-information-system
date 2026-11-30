# Week 1 activity report

- **Course** System Programming
- **Project** Student Information System with Docker Containers
- **Scheduled project week** 25 November–1 December 2025
- **Scheduled check-in** 2 December 2025
- **Date of this record** 30 November 2026

| Week 1 requirement | Status and evidence |
| --- | --- |
| GitHub repository with `main` and `develop` | Local Git repository with both branches and two feature branches. GitHub publication is pending school-account verification and access. |
| Minimum of 5 commits | Six feature commits, plus the initial repository commit. The feature commits record local scaffold and planning work prepared with Codex on 30 November 2026. GitHub activity is pending publication. |
| Minimum of 3 issues and 2 PRs | Three issue drafts and two PR drafts with self-review checklists are ready. GitHub issue and PR IDs are pending. |
| GitHub Projects plan and weekly Wiki note | Initial board, tasks, statuses and milestones are documented. This report is the Week 1 Wiki draft. Both are pending publication. |
| Initial README, LICENSE and .gitignore | Included, with Ubuntu setup commands, a CMake build guide and an MIT license. |
| Docker Hub account with school email | Account creation or school-email verification is unconfirmed. |
| Ubuntu, Docker, C++ compiler and libpqxx ready | The C++17 starter built on Windows with CMake and MSVC using `SIS_WITH_LIBPQXX=OFF`. Ubuntu, Docker Engine and the libpqxx-enabled build still need verification. |
| Dockerfile and Bash skeletons | An Ubuntu-based Dockerfile, `start.sh` and `stop.sh` are included. Both scripts have LF line endings and executable Git modes. Bash execution and ShellCheck checks are pending. |

## Local build and CLI checks

The Windows Release build succeeded. Running the CLI without arguments, with `--help`, and with `-h` displayed usage and returned 0. An unknown command and an extra argument returned 2 with an error message. The CMake build for Ubuntu is configured to resolve libpqxx through pkg-config.

## Next scheduled work

Week 2 covers the official PostgreSQL container, private bridge network, named volume, database readiness, orchestration scripts, environment configuration and the first Docker Hub image. Week 3 covers database connections and transactions, student CRUD, tests, CI and the final documentation.
