# Week 1 issue drafts

Create these as three issues under the Week 1 Check-in milestone. Use the issue numbers assigned by GitHub in the pull requests and on the project board.

## Set up repository access and verify the Ubuntu toolchain

Create the GitHub repository under the account registered with the official school email. Verify the Docker Hub account with the same institutional email requirement. Use Ubuntu 24.04 LTS for Docker Engine, a C++ compiler, CMake, pkg-config, libpqxx and ShellCheck.

- [ ] `main` and `develop` exist remotely, and work is submitted from feature branches by pull request.
- [ ] GitHub and Docker Hub accounts meet the school's email requirement.
- [ ] Record Docker server availability, compiler and CMake versions, and `pkg-config --modversion libpqxx`.
- [ ] Record a successful Docker smoke run and ShellCheck result.

## Add initial documentation and plan the three project weeks

Write the initial README and record the repository layout, build commands and weekly scope. Include a license, ignore rules, a PR self-review checklist and the initial project tasks.

- [ ] README, LICENSE and .gitignore are present.
- [ ] GitHub Projects has the initial issues, a Status view and week or milestone assignments.
- [ ] A Week 1 note in GitHub Wiki records completed work, checks and blockers accurately.

## Add the C++ CLI, Dockerfile and Bash script skeletons

Create the C++17 CLI and CMake target and add the Ubuntu Dockerfile. Add the Week 1 start and stop entry points so the CLI can run as a temporary container and the future lifecycle work has clear entry points.

- [ ] The CLI builds and displays its help.
- [ ] The Dockerfile builds with libpqxx enabled and the image can run the CLI help.
- [ ] `scripts/start.sh` and `scripts/stop.sh` are executable and pass Bash syntax and ShellCheck checks.
- [ ] Database networking, readiness, persistence and CRUD are tracked under later milestones.
