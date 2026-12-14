#include "sis/cli.hpp"
#include "sis/validation.hpp"

#ifdef SIS_WITH_LIBPQXX
#include "sis/student_store.hpp"
#endif

#include <algorithm>
#include <array>
#include <exception>
#include <iostream>
#include <string>

namespace sis {
namespace {

struct Arguments {
    std::optional<std::int64_t> id;
    std::optional<std::string> name;
    std::optional<std::string> surname;
    std::optional<std::string> department;
    std::optional<std::string> email;
};

constexpr int runtime_error = 1;
constexpr int usage_error = 2;
constexpr int missing_student = 3;
constexpr int duplicate_student = 4;

void print_help() {
    std::cout << "Student Information System\n"
              << "Usage: sis [--help|-h]\n"
              << "       sis init\n"
              << "       sis add --id ID --name NAME --surname SURNAME --dept DEPARTMENT --email EMAIL\n"
              << "       sis list\n"
              << "       sis update --id ID [--name NAME] [--surname SURNAME] [--dept DEPARTMENT] [--email EMAIL]\n"
              << "       sis delete --id ID\n"
              << "Update requires at least one field. List prints tab-separated records ordered by ID.\n";
}

int report(std::string_view action, std::string_view message, int status) {
    std::cerr << "sis[" << action << "]: " << message << '\n';
    return status;
}

std::string parse_arguments(std::string_view action, int argc, char* argv[], Arguments& args) {
    if (action == "list" || action == "init") {
        return argc == 2 ? "" : "This command takes no options. Run sis --help for usage.";
    }

    struct Field {
        std::string_view flag;
        std::optional<std::string>& value;
        bool (*validate)(std::string_view) noexcept;
        std::string_view failure;
    };
    const std::array<Field, 4> fields{{
        {"--name", args.name, valid_name, "Name must contain 1 to 100 characters and no controls."},
        {"--surname", args.surname, valid_name, "Surname must contain 1 to 100 characters and no controls."},
        {"--dept", args.department, valid_department, "Department must contain 1 to 120 characters and no controls."},
        {"--email", args.email, valid_email, "Enter a valid email address such as student@example.com."},
    }};

    for (int index = 2; index < argc; index += 2) {
        if (index + 1 == argc) {
            return "Every option requires a value. Run sis --help for usage.";
        }
        const std::string_view flag = argv[index];
        const std::string_view value = argv[index + 1];
        if (flag == "--id") {
            if (args.id) {
                return "Specify --id only once.";
            }
            args.id = parse_student_id(value);
            if (!args.id) {
                return "The ID must be a positive integer up to 9223372036854775807.";
            }
            continue;
        }

        if (action == "delete") {
            return "Delete accepts only --id. Run sis --help for usage.";
        }
        const auto field = std::find_if(fields.begin(), fields.end(),
                                        [flag](const Field& entry) { return entry.flag == flag; });
        if (field == fields.end()) {
            return "Unknown option. Run sis --help for usage.";
        }
        if (field->value) {
            return "Specify " + std::string{field->flag} + " only once.";
        }
        if (!field->validate(value)) {
            return std::string{field->failure};
        }
        field->value.emplace(value);
    }

    if (!args.id) {
        return "Provide --id. Run sis --help for usage.";
    }
    if (action == "add" && !(args.name && args.surname && args.department && args.email)) {
        return "Add requires --name, --surname, --dept and --email. Run sis --help for usage.";
    }
    if (action == "update" && !(args.name || args.surname || args.department || args.email)) {
        return "Provide at least one field to update. Run sis --help for usage.";
    }
    return {};
}

#ifdef SIS_WITH_LIBPQXX
int execute(std::string_view action, const Arguments& args) {
    try {
        StudentStore store;
        if (action == "init") {
            std::cout << "Student database is ready.\n";
        } else if (action == "add") {
            if (!store.add({*args.id, *args.name, *args.surname, *args.department, *args.email})) {
                return report(action, "That student ID already exists. Choose a different ID.", duplicate_student);
            }
            std::cout << "Student added.\n";
        } else if (action == "list") {
            const auto students = store.list();
            std::cout << "id\tname\tsurname\tdepartment\temail\n";
            for (const auto& student : students) {
                std::cout << student.id << '\t' << student.name << '\t' << student.surname
                          << '\t' << student.department << '\t' << student.email << '\n';
            }
        } else if (action == "update") {
            if (!store.update(*args.id, {args.name, args.surname, args.department, args.email})) {
                return report(action, "Student ID was not found. Run sis list to check existing IDs.", missing_student);
            }
            std::cout << "Student updated.\n";
        } else if (action == "delete") {
            if (!store.remove(*args.id)) {
                return report(action, "Student ID was not found. Run sis list to check existing IDs.", missing_student);
            }
            std::cout << "Student deleted.\n";
        }
    } catch (const pqxx::unique_violation&) {
        return report(action, "That email already belongs to a student. Choose a different email.", duplicate_student);
    } catch (const pqxx::in_doubt_error&) {
        return report(action, "The database could not confirm the commit. Run sis list before retrying.", runtime_error);
    } catch (const pqxx::broken_connection&) {
        return report(action, "PostgreSQL connection failed. Check the database container and connection settings.", runtime_error);
    } catch (const pqxx::sql_error&) {
        return report(action, "PostgreSQL could not complete the operation. Check database permissions and schema.", runtime_error);
    } catch (const std::exception&) {
        return report(action, "The operation could not be completed. Check the application and database status.", runtime_error);
    }

    std::clog << "sis[" << action << "]: completed\n";
    return 0;
}
#endif

}  // namespace

int run_cli(int argc, char* argv[]) {
    const std::string_view action = argc > 1 ? argv[1] : "--help";
    if (argc <= 2 && (action == "--help" || action == "-h")) {
        print_help();
        return 0;
    }
    if (action != "init" && action != "add" && action != "list" && action != "update" &&
        action != "delete") {
        return report("cli", "Unknown command. Run sis --help for usage.", usage_error);
    }

    Arguments args;
    const auto problem = parse_arguments(action, argc, argv, args);
    if (!problem.empty()) {
        return report(action, problem, usage_error);
    }

#ifdef SIS_WITH_LIBPQXX
    return execute(action, args);
#else
    return report(action, "PostgreSQL support is unavailable. Build with SIS_WITH_LIBPQXX=ON.", runtime_error);
#endif
}

}  // namespace sis
