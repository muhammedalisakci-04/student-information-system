#include "sis/validation.hpp"

#include <cstdint>
#include <iostream>
#include <limits>
#include <string>
#include <string_view>

namespace {

void check(bool condition, std::string_view label, int& failures) {
    std::cout << (condition ? "PASS " : "FAIL ") << label << '\n';
    failures += !condition;
}

}  // namespace

int main() {
    int failures = 0;
    check(sis::parse_student_id("1001") == 1001, "positive student ID", failures);
    check(sis::parse_student_id("9223372036854775807") ==
              std::numeric_limits<std::int64_t>::max(),
          "maximum BIGINT student ID", failures);
    check(!sis::parse_student_id("0") && !sis::parse_student_id("-1") &&
              !sis::parse_student_id("1001x") && !sis::parse_student_id(" 1001"),
          "invalid student IDs", failures);
    check(!sis::parse_student_id("9223372036854775808"),
          "overflowing student ID", failures);
    check(sis::valid_name("Çağla") && sis::valid_name("O'Connor"),
          "names with accents and apostrophes", failures);
    check(!sis::valid_name("   ") && !sis::valid_name("Ali\tVeli"),
          "blank and control-separated names", failures);
    check(sis::valid_name(std::string(100, 'a')) &&
              !sis::valid_name(std::string(101, 'a')),
          "name length limit", failures);
    check(sis::valid_department("Computer Engineering") &&
              !sis::valid_department(std::string(121, 'x')),
          "department length limit", failures);
    check(sis::valid_email("test+course@example.edu.tr"),
          "valid email with a subaddress", failures);
    check(!sis::valid_email("missing-at.example.edu") &&
              !sis::valid_email("x@") &&
              !sis::valid_email("x y@example.edu") &&
              !sis::valid_email("x@example.edu\n"),
          "malformed emails", failures);
    return failures == 0 ? 0 : 1;
}
