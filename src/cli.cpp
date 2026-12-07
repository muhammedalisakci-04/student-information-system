#include "sis/cli.hpp"

#include <iostream>
#include <string_view>

namespace sis {

int run_cli(int argc, char* argv[]) {
    if (argc == 1 ||
        (argc == 2 &&
         (std::string_view{argv[1]} == "--help" || std::string_view{argv[1]} == "-h"))) {
        std::cout << "Student Information System\n"
                  << "Usage: sis [--help|-h]\n"
                  << "Week 2 CLI scaffold. Student commands will be added in Week 3.\n";
        return 0;
    }

    std::cerr << "Invalid arguments. Run sis --help for usage.\n";
    return 2;
}

}  // namespace sis
