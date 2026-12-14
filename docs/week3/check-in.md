# Week 3 check-in

The final submission deadline is 18 December 2026. Presentations are scheduled for 22–29 December 2026.

## Implementation

- The C++ CLI implements add, list, update and delete through libpqxx. Startup initializes the schema on the existing named volume.
- The database layer uses parameters for values and transactions for writes. Error messages distinguish invalid input, a missing record and a duplicate ID or email.
- Bash operates two containers on an internal bridge. `stop.sh` preserves the database volume and `reset.sh` removes it after confirmation.
- The validation and integration tests cover invalid input, CRUD, rollback, a repeated start and volume persistence. [GitHub Actions](https://github.com/muhammedalisakci-04/student-information-system/actions)

## Course materials

- [Installation guide](../../INSTALL.md), [user manual](../../MANUAL.md) and [presentation materials](../presentation/)
- [Week 1 activity report](../week1/check-in.md) and [Week 2 check-in](../week2/check-in.md)
- [Final milestone](https://github.com/muhammedalisakci-04/student-information-system/milestone/3), [project board](https://github.com/users/muhammedalisakci-04/projects/1/views/1) and [Wiki](https://github.com/muhammedalisakci-04/student-information-system/wiki)
- [Docker Hub application tags](https://hub.docker.com/r/muhammedalisakci/sis-project-app/tags)

The Week 1 report and Week 2 Docker evidence are available in the repository. Use the PR checklists to record the student's review. The Blackboard submission and live presentation are separate course activities.
