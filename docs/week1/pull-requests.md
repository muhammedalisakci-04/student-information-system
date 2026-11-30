# Week 1 pull request drafts

Use these descriptions with actual issue numbers and confirmed test results. Both PRs target `develop`. Keep the individual commits with a merge commit if the repository permits it. Record the self-review in the PR body or comments.

## Document the project and Week 1 workflow

- **Base** `develop`
- **Head** `feature/week1-planning`
- **Related issue** Add initial documentation and plan the three project weeks

Adds the initial README, MIT license, ignore rules, project plan, issue and PR drafts, and the Week 1 activity note.

- [ ] I reviewed the README, file paths, milestone dates and scope.
- [ ] I checked the ignore rules and reviewed the diff for credentials and personal data.
- [ ] I added the real issue number and recorded what is still waiting for GitHub access.

## Add the C++ and Docker starter

- **Base** `develop`
- **Head** `feature/week1-scaffolding`
- **Related issues** Add the C++ CLI, Dockerfile and Bash script skeletons. Set up repository access and verify the Ubuntu toolchain.

Adds the CMake CLI target, libpqxx build configuration, Dockerfile, and the first start and stop scripts. The CLI help is the Week 1 smoke test.

- [ ] I reviewed the C++ and CMake build configuration.
- [ ] I recorded the CLI help, invalid-argument and container smoke check results.
- [ ] I checked Bash syntax, ShellCheck, executable file modes and LF line endings.
- [ ] I linked the real issue numbers and documented checks still pending.

If `main` is the default branch, use ordinary `#number` references in PRs to `develop` and update issue status when the work is accepted. GitHub interprets automatic closing keywords when the PR targets the default branch. [GitHub documentation on linking issues](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue)
