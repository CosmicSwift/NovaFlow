include <iostream>
#include <fstream>
#include <string>
#include <vector>
#include <regex>

struct ValidationResult {
    bool valid;
    int line_count;
    int node_count;
    std::string message;
};

ValidationResult analyze_novaflow(const std::string& filepath) {
    std::ifstream file(filepath);
    if (!file.is_open()) {
        return {false, 0, 0, "[ERROR] Unable to open NovaFlow source: " + filepath};
    }
    std::string line;
    int lines = 0, braces = 0, nodes = 0;
    std::regex node_regex(R"(\b(flow|stream|node|fn)\b)");
    while (std::getline(file, line)) {
        lines++;
        for (char c : line) {
            if (c == '{') braces++;
            if (c == '}') braces--;
        }
        if (braces < 0) {
            return {false, lines, nodes, "[SYNTAX ERROR] Unmatched '}' at line " + std::to_string(lines)};
        }
        if (std::regex_search(line, node_regex)) {
            nodes++;
        }
    }
    if (braces != 0) {
        return {false, lines, nodes, "[SYNTAX ERROR] Unclosed '{' block detected in file."};
    }
    return {true, lines, nodes, "[OK] Verified " + std::to_string(lines) + " lines, " + std::to_string(nodes) + " NovaFlow blocks."};
}

void execute_novaflow(const std::string& filepath) {
    ValidationResult res = analyze_novaflow(filepath);
    if (!res.valid) {
        std::cerr << res.message << std::endl;
        return;
    }
    std::cout << "[EXTRAWATER RUNTIME] Starting execution for " << filepath << "..." << std::endl;
    std::ifstream file(filepath);
    std::string line;
    std::regex emit_regex(R"(emit\s+\"(.*)\")");
    std::smatch match;
    while (std::getline(file, line)) {
        if (std::regex_search(line, match, emit_regex)) {
            std::cout << "  >> EMIT: " << match[1].str() << std::endl;
        }
    }
    std::cout << "[EXTRAWATER RUNTIME] Finished (" << res.node_count << " nodes processed)." << std::endl;
}

int main(int argc, char* argv[]) {
    if (argc < 3) {
        std::cerr << "Usage: extrawater_core [--check | --run] <file.nf>" << std::endl;
        return 1;
    }
    std::string mode = argv[1];
    std::string target = argv[2];
    if (mode == "--check") {
        ValidationResult res = analyze_novaflow(target);
        std::cout << res.message << std::endl;
        return res.valid ? 0 : 1;
    } else if (mode == "--run") {
        execute_novaflow(target);
    }
    return 0;
}
