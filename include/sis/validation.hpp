#pragma once

#include <cstdint>
#include <optional>
#include <string_view>

namespace sis {

bool valid_name(std::string_view value) noexcept;
bool valid_department(std::string_view value) noexcept;
bool valid_email(std::string_view value) noexcept;
std::optional<std::int64_t> parse_student_id(std::string_view value) noexcept;

}  // namespace sis
