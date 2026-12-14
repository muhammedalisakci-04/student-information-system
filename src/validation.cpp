#include "sis/validation.hpp"

#include <charconv>
#include <cstddef>

namespace sis {
namespace {

bool is_space(std::uint32_t code_point) noexcept {
    return code_point == 0x20 || code_point == 0xa0 || code_point == 0x1680 ||
           (code_point >= 0x2000 && code_point <= 0x200a) || code_point == 0x202f ||
           code_point == 0x205f || code_point == 0x3000;
}

bool valid_text(std::string_view value, std::size_t max_length) noexcept {
    std::size_t length = 0;
    bool has_content = false;

    for (std::size_t offset = 0; offset < value.size();) {
        const auto lead = static_cast<unsigned char>(value[offset++]);
        std::uint32_t code_point = lead;
        std::uint32_t minimum = 0;
        std::size_t continuation_count = 0;
        if ((lead & 0xe0) == 0xc0) {
            code_point = lead & 0x1f;
            minimum = 0x80;
            continuation_count = 1;
        } else if ((lead & 0xf0) == 0xe0) {
            code_point = lead & 0x0f;
            minimum = 0x800;
            continuation_count = 2;
        } else if ((lead & 0xf8) == 0xf0) {
            code_point = lead & 0x07;
            minimum = 0x10000;
            continuation_count = 3;
        } else if (lead >= 0x80) {
            return false;
        }

        if (continuation_count > value.size() - offset) {
            return false;
        }
        for (std::size_t index = 0; index < continuation_count; ++index) {
            const auto byte = static_cast<unsigned char>(value[offset++]);
            if ((byte & 0xc0) != 0x80) {
                return false;
            }
            code_point = (code_point << 6) | (byte & 0x3f);
        }

        if (code_point < minimum || code_point > 0x10ffff ||
            (code_point >= 0xd800 && code_point <= 0xdfff) || code_point < 0x20 ||
            (code_point >= 0x7f && code_point <= 0x9f) || code_point == 0x2028 ||
            code_point == 0x2029 || ++length > max_length) {
            return false;
        }
        has_content = has_content || !is_space(code_point);
    }

    return has_content;
}

bool ascii_alphanumeric(char character) noexcept {
    return (character >= 'A' && character <= 'Z') ||
           (character >= 'a' && character <= 'z') ||
           (character >= '0' && character <= '9');
}

bool valid_local_part(std::string_view value) noexcept {
    constexpr std::string_view punctuation = "!#$%&'*+-/=?^_`{|}~.";
    if (value.empty() || value.size() > 64 || value.front() == '.' ||
        value.back() == '.' || value.find("..") != std::string_view::npos) {
        return false;
    }
    for (const auto character : value) {
        if (!ascii_alphanumeric(character) &&
            punctuation.find(character) == std::string_view::npos) {
            return false;
        }
    }
    return true;
}

bool valid_domain(std::string_view value) noexcept {
    if (value.find('.') == std::string_view::npos) {
        return false;
    }
    for (;;) {
        const auto separator = value.find('.');
        const auto label = value.substr(0, separator);
        if (label.empty() || label.size() > 63 || !ascii_alphanumeric(label.front()) ||
            !ascii_alphanumeric(label.back())) {
            return false;
        }
        for (const auto character : label) {
            if (!ascii_alphanumeric(character) && character != '-') {
                return false;
            }
        }
        if (separator == std::string_view::npos) {
            return true;
        }
        value.remove_prefix(separator + 1);
    }
}

}  // namespace

bool valid_name(std::string_view value) noexcept {
    return valid_text(value, 100);
}

bool valid_department(std::string_view value) noexcept {
    return valid_text(value, 120);
}

bool valid_email(std::string_view value) noexcept {
    const auto at = value.find('@');
    return value.size() <= 254 && at != std::string_view::npos &&
           valid_local_part(value.substr(0, at)) && valid_domain(value.substr(at + 1));
}

std::optional<std::int64_t> parse_student_id(std::string_view value) noexcept {
    if (value.empty()) {
        return std::nullopt;
    }
    std::int64_t id = 0;
    const auto end = value.data() + value.size();
    const auto parsed = std::from_chars(value.data(), end, id);
    if (parsed.ec != std::errc{} || parsed.ptr != end || id <= 0) {
        return std::nullopt;
    }
    return id;
}

}  // namespace sis
