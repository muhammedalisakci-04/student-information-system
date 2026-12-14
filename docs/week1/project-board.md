# GitHub Projects plan

- **Project name** `Student Information System`
- **Layout** Board grouped by Status with Todo, In Progress and Done
- **Fields** Status and Week (Week 1, Week 2, Week 3)
- **Repository milestones** Week 1 Check-in (2 December 2026), Week 2 Check-in (9 December 2026), Final Submission (18 December 2026)

The course schedule uses the corrected year, 2026. The project started on 25 November, with presentations scheduled for 22–29 December. Use actual dates in the activity history and check-in.

| Work item | Week | Suggested starting status | Acceptance evidence |
| --- | --- | --- | --- |
| Set up the repository and development tools | 1 | In Progress | Remote branches and verified school accounts, Ubuntu tool checks and Docker smoke run |
| Prepare the README, license and work plan | 1 | In Progress | Planning PR merged, issues on the board and a progress note in the Wiki |
| Create the C++ and Docker starter | 1 | In Progress | Scaffolding PR merged and CLI smoke check recorded |
| Run PostgreSQL and the CLI on a private Docker network | 2 | Todo | Repeated start, named-volume persistence and `pg_isready` check |
| Add stop, status and environment configuration | 2 | Todo | Clean stop, accurate status and ignored local `.env` |
| Push and verify the first Docker Hub image | 2 | Todo | Public image pull and README link |
| Implement student CRUD with libpqxx transactions | 3 | Todo | CRUD demo, rollback, validation and error logging |
| Add unit and integration tests and CI | 3 | Todo | At least 8–10 tests and a green GitHub Actions run |
| Finalize scripts, release and submission materials | 3 | Todo | Reset and push checks, docs, release, demo materials and Blackboard package |

Use the first three [issue drafts](issues.md) for the Week 1 check-in. Add each issue to the board, set its Week and milestone, and update its Status as work progresses. Record technical decisions in the relevant issue. Add implementation evidence before moving an item to Done.
