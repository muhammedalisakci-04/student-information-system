#include "sis/student_store.hpp"

namespace sis {

StudentStore::StudentStore()
    : connection_{"application_name=sis connect_timeout=5 client_encoding=UTF8"},
      quiet_notices_{connection_} {
    pqxx::work transaction{connection_};
    const auto schema_exists = transaction.exec1(
        "SELECT to_regclass('public.sis_students') IS NOT NULL")[0].as<bool>();

    if (!schema_exists) {
        // Serialize the initial table and index creation across CLI processes.
        transaction.exec("SELECT pg_advisory_xact_lock(160015949, 1)");
        transaction.exec(R"(
            CREATE TABLE IF NOT EXISTS public.sis_students (
                id bigint PRIMARY KEY CHECK (id > 0),
                name varchar(100) NOT NULL,
                surname varchar(100) NOT NULL,
                department varchar(120) NOT NULL,
                email varchar(254) NOT NULL
            )
        )");
        transaction.exec(R"(
            CREATE UNIQUE INDEX IF NOT EXISTS sis_students_email_unique
            ON public.sis_students (lower(email COLLATE "C"))
        )");
    }
    transaction.commit();
}

bool StudentStore::add(const Student& student) {
    pqxx::work transaction{connection_};
    const auto inserted = transaction.exec_params(R"(
        INSERT INTO public.sis_students (id, name, surname, department, email)
        VALUES ($1, $2, $3, $4, $5)
        ON CONFLICT (id) DO NOTHING
    )", student.id, student.name, student.surname, student.department, student.email);
    transaction.commit();
    return inserted.affected_rows() == 1;
}

std::vector<Student> StudentStore::list() {
    pqxx::work transaction{connection_};
    const auto records = transaction.exec(R"(
        SELECT id, name, surname, department, email FROM public.sis_students ORDER BY id
    )");

    std::vector<Student> students;
    students.reserve(records.size());
    for (const auto& row : records) {
        students.push_back({row[0].as<std::int64_t>(), row[1].as<std::string>(),
                            row[2].as<std::string>(), row[3].as<std::string>(),
                            row[4].as<std::string>()});
    }
    transaction.commit();
    return students;
}

bool StudentStore::update(std::int64_t id, const StudentChanges& changes) {
    pqxx::work transaction{connection_};
    const auto updated = transaction.exec_params(R"(
        UPDATE public.sis_students
        SET name = COALESCE($2::text, name),
            surname = COALESCE($3::text, surname),
            department = COALESCE($4::text, department),
            email = COALESCE($5::text, email)
        WHERE id = $1
    )", id, changes.name, changes.surname, changes.department, changes.email);
    transaction.commit();
    return updated.affected_rows() == 1;
}

bool StudentStore::remove(std::int64_t id) {
    pqxx::work transaction{connection_};
    const auto deleted = transaction.exec_params("DELETE FROM public.sis_students WHERE id = $1", id);
    transaction.commit();
    return deleted.affected_rows() == 1;
}

}  // namespace sis
