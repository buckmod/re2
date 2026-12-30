#include <re2/filtered_re2.h>
#include <re2/re2.h>
#include <re2/set.h>
#include <re2/stringpiece.h>

#include <string>
#include <vector>

int main() {
    re2::StringPiece text = "東京:42";
    std::string city;
    int id = 0;
    if (!RE2::FullMatch(text, R"((\p{Han}+):(\d+))", &city, &id) ||
        city != "東京" || id != 42) {
        return 1;
    }

    RE2::Set patterns(RE2::DefaultOptions, RE2::ANCHOR_BOTH);
    std::vector<int> matches;
    if (patterns.Add(".*:42", nullptr) != 0 || !patterns.Compile() ||
        !patterns.Match(text, &matches) || matches != std::vector<int>{0}) {
        return 2;
    }

    re2::FilteredRE2 filter;
    int index = -1;
    if (filter.Add("東京", RE2::DefaultOptions, &index) != RE2::NoError) {
        return 3;
    }
    return filter.SlowFirstMatch(text) == index ? 0 : 4;
}
