#include <curl/curl.h>

#include <filesystem>
#include <fstream>
#include <iostream>
#include <string>

namespace fs = std::filesystem;

constexpr std::size_t MAX_DOWNLOAD_SIZE = 10 * 1024 * 1024; // 10 MiB

struct DownloadContext {
    std::ofstream output;
    std::size_t bytesWritten = 0;
    bool exceededLimit = false;
};

std::string trim(const std::string& text) {
    const auto first = text.find_first_not_of(" \t\r\n");
    if (first == std::string::npos) {
        return {};
    }

    const auto last = text.find_last_not_of(" \t\r\n");
    return text.substr(first, last - first + 1);
}

bool startsWith(const std::string& text, const std::string& prefix) {
    return text.rfind(prefix, 0) == 0;
}

bool readFile(const fs::path& path, std::string& content) {
    std::ifstream input(path, std::ios::binary);
    if (!input) {
        std::cerr << "Error: cannot open " << path << '\n';
        return false;
    }

    content.assign(std::istreambuf_iterator<char>(input),
                   std::istreambuf_iterator<char>());

    if (input.bad()) {
        std::cerr << "Error: failed while reading " << path << '\n';
        return false;
    }
    return true;
}

void displayFile(const fs::path& path) {
    std::string content;
    if (readFile(path, content)) {
        std::cout << content;
        if (!content.empty() && content.back() != '\n') {
            std::cout << '\n';
        }
    }
}

void processFile(const fs::path& path) {
    std::string content;
    if (!readFile(path, content)) {
        return;
    }

    std::size_t lines = 0;
    std::size_t blankLines = 0;
    std::size_t commentLines = 0;
    std::size_t modules = 0;
    std::size_t imports = 0;
    std::size_t functions = 0;
    std::size_t flows = 0;

    std::size_t start = 0;
    while (start < content.size()) {
        const auto end = content.find('\n', start);
        const std::string rawLine = content.substr(
            start, end == std::string::npos ? std::string::npos : end - start);
        const std::string line = trim(rawLine);

        ++lines;
        if (line.empty()) {
            ++blankLines;
        } else if (startsWith(line, "//")) {
            ++commentLines;
        } else {
            if (startsWith(line, "module ")) ++modules;
            if (startsWith(line, "import ")) ++imports;
            if (startsWith(line, "func ")) ++functions;
            if (startsWith(line, "flow ")) ++flows;
        }

        if (end == std::string::npos) {
            break;
        }
        start = end + 1;
    }

    std::cout << "NovaFlow file: " << path << '\n'
              << "Lines:        " << lines << '\n'
              << "Blank lines:  " << blankLines << '\n'
              << "Comments:     " << commentLines << '\n'
              << "Modules:      " << modules << '\n'
              << "Imports:      " << imports << '\n'
              << "Functions:    " << functions << '\n'
              << "Flows:        " << flows << '\n';
}

std::size_t writeDownloadData(char* data, std::size_t size,
                              std::size_t count, void* userData) {
    auto* context = static_cast<DownloadContext*>(userData);
    const std::size_t bytes = size * count;

    if (bytes > MAX_DOWNLOAD_SIZE - context->bytesWritten) {
        context->exceededLimit = true;
        return 0; // Abort the download.
    }

    context->output.write(data, static_cast<std::streamsize>(bytes));
    if (!context->output) {
        return 0;
    }

    context->bytesWritten += bytes;
    return bytes;
}

bool downloadFile(const std::string& url, const fs::path& destination) {
    if (destination.extension() != ".nf") {
        std::cerr << "Error: destination must have a .nf extension\n";
        return false;
    }

    const fs::path temporaryPath = destination.string() + ".part";
    DownloadContext context;
    context.output.open(temporaryPath, std::ios::binary | std::ios::trunc);

    if (!context.output) {
        std::cerr << "Error: cannot create " << temporaryPath << '\n';
        return false;
    }

    CURL* curl = curl_easy_init();
    if (!curl) {
        std::cerr << "Error: could not initialize libcurl\n";
        context.output.close();
        fs::remove(temporaryPath);
        return false;
    }

    char errorBuffer[CURL_ERROR_SIZE] = {};
    curl_easy_setopt(curl, CURLOPT_URL, url.c_str());
    curl_easy_setopt(curl, CURLOPT_FOLLOWLOCATION, 1L);
    curl_easy_setopt(curl, CURLOPT_MAXREDIRS, 5L);
    curl_easy_setopt(curl, CURLOPT_FAILONERROR, 1L);
    curl_easy_setopt(curl, CURLOPT_CONNECTTIMEOUT, 15L);
    curl_easy_setopt(curl, CURLOPT_TIMEOUT, 60L);
    curl_easy_setopt(curl, CURLOPT_USERAGENT, "nfutil/1.0");
    curl_easy_setopt(curl, CURLOPT_ERRORBUFFER, errorBuffer);
    curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, writeDownloadData);
    curl_easy_setopt(curl, CURLOPT_WRITEDATA, &context);

    // Restrict both the initial URL and redirects to HTTP and HTTPS.
    curl_easy_setopt(curl, CURLOPT_PROTOCOLS, CURLPROTO_HTTP | CURLPROTO_HTTPS);
    curl_easy_setopt(curl, CURLOPT_REDIR_PROTOCOLS,
                     CURLPROTO_HTTP | CURLPROTO_HTTPS);

    const CURLcode result = curl_easy_perform(curl);
    curl_easy_cleanup(curl);
    context.output.close();

    if (result != CURLE_OK) {
        std::cerr << "Download failed: "
                  << (context.exceededLimit
                          ? "file exceeds the 10 MiB limit"
                          : (errorBuffer[0] ? errorBuffer : curl_easy_strerror(result)))
                  << '\n';
        fs::remove(temporaryPath);
        return false;
    }

    std::error_code ec;
    fs::rename(temporaryPath, destination, ec);
    if (ec) {
        std::cerr << "Error: could not save " << destination
                  << ": " << ec.message() << '\n';
        fs::remove(temporaryPath);
        return false;
    }

    std::cout << "Downloaded " << context.bytesWritten
              << " bytes to " << destination << '\n';
    return true;
}

void printUsage(const char* program) {
    std::cerr << "Usage:\n"
              << "  " << program << " read <file.nf>\n"
              << "  " << program << " process <file.nf>\n"
              << "  " << program << " download <http(s)-url> <output.nf>\n";
}

int main(int argc, char* argv[]) {
    if (argc < 3) {
        printUsage(argv[0]);
        return 1;
    }

    const std::string command = argv[1];

    if (command == "read" && argc == 3) {
        displayFile(argv[2]);
        return 0;
    }

    if (command == "process" && argc == 3) {
        processFile(argv[2]);
        return 0;
    }

    if (command == "download" && argc == 4) {
        if (curl_global_init(CURL_GLOBAL_DEFAULT) != CURLE_OK) {
            std::cerr << "Error: could not initialize libcurl\n";
            return 1;
        }

        const bool ok = downloadFile(argv[2], argv[3]);
        curl_global_cleanup();
        return ok ? 0 : 1;
    }

    printUsage(argv[0]);
    return 1;
}
