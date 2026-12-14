# Presentation Q&A

## Why use separate containers?

The application and PostgreSQL have separate images and lifecycles. Docker gives them DNS-based access to each other on an internal bridge. PostgreSQL needs no published host port for this workflow, and the application runs as a non-root user inside its own container.

## How does a new app know the database is ready?

The startup script waits for PostgreSQL readiness and checks connectivity from the application side. Readiness establishes that PostgreSQL is accepting connections. The application-side check exercises the configured connection from its container.

## What survives stop and reset?

`stop.sh` removes the containers and their network while keeping the named database volume. A later start can reuse the persisted data. `reset.sh --yes` also removes the database volume. Use it for a disposable stack.

## Why use a parameterized query?

The statement holds the SQL structure. Values for student IDs, names, departments and email are bound separately through libpqxx. PostgreSQL treats those values as data.

## How do transactions handle a failed write?

Try updating a department and assigning an email already used by a second student in the same command. PostgreSQL rejects the update. The uncommitted `pqxx::work` rolls back as the exception unwinds, and the CLI returns 4. Both fields keep their previous values. A duplicate ID on insert also returns 4 because `ON CONFLICT (id) DO NOTHING` skips the row.

## How does a partial update work?

The command targets a student ID and accepts the fields to change. The live demonstration changes the department and then lists the record to show that its email address is unchanged.

## Where do results and diagnostics go?

Listings and regular command output go to standard output. Diagnostics go to standard error, so standard output can be redirected separately for processing.

## What do the tests exercise?

CTest runs the compiled test targets. The shell integration checks run the project against PostgreSQL in Docker and exercise its deployed CLI and lifecycle. The GitHub Actions log ties those checks to a source revision.

## What does the Docker Hub tag represent?

`muhammedalisakci/sis-project-app:v1.0` identifies the application release image. The deployment also needs the separate PostgreSQL service and its named volume. The tag page and GitHub Actions provide distinct evidence for publication and build verification.

## Which parts are shown live?

Start with the stack status and add one fictional record. List it, update its department, and demonstrate a duplicate ID. Add a second student to demonstrate rollback on an email conflict, then remove that second student. Show that a stop and start cycle preserves the first record. Finish by deleting it and confirming the deletion in a listing.
