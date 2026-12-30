#include <absl/strings/str_cat.h>
#include <absl/strings/string_view.h>
#include <re2/re2.h>

int main() {
    const auto input = absl::StrCat("port=", 443);
    absl::string_view text = input;
    int port = 0;
    return RE2::FullMatch(text, R"(port=(\d+))", &port) && port == 443 ? 0 : 1;
}
