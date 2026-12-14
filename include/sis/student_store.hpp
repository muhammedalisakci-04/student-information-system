#pragma once

#include <cstdint>
#include <optional>
#include <string>
#include <vector>

#include <pqxx/pqxx>

namespace sis {

struct Student {
    std::int64_t id;
    std::string name;
    std::string surname;
    std::string department;
    std::string email;
};

struct StudentChanges {
    std::optional<std::string> name;
    std::optional<std::string> surname;
    std::optional<std::string> department;
    std::optional<std::string> email;
};

class StudentStore {
public:
    StudentStore();

    bool add(const Student& student);
    std::vector<Student> list();
    bool update(std::int64_t id, const StudentChanges& changes);
    bool remove(std::int64_t id);

private:
    pqxx::connection connection_;
    pqxx::quiet_errorhandler quiet_notices_;
};

}  // namespace sis
