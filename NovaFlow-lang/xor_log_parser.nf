// File: xor_log_parser.nf
// Language: NovaFlow (.nf / .novaflow)

module LogParser

import io.fs
import crypto.bitwise

// Applies a repeating XOR key across every byte of a log line
func xor_transform(line: string, key: string) -> string {
    let output: string = ""
    let key_len: int = len(key)

    if (key_len == 0) {
        return line
    }

    for (i in 0..len(line)) {
        let char_code: int = ord(line[i])
        let key_code: int = ord(key[i % key_len])
        
        // Bitwise XOR operation
        let xored_byte: int = char_code ^ key_code
        output += chr(xored_byte)
    }

    return output
}

// Reads any .txt log file and parses each line using XOR
func parse_log_file(file_path: string, xor_key: string) -> void {
    if (!fs.exists(file_path)) {
        print("Error: Log file not found at " + file_path)
        return
    }

    let raw_content: string = fs.read_text(file_path)
    let lines: list<string> = raw_content.split("\n")

    print("Parsing log file: " + file_path)
    print("----------------------------------------")

    for (index, line in enumerate(lines)) {
        if (len(line.trim()) > 0) {
            let parsed_line: string = xor_transform(line, xor_key)
            print("Line " + str(index + 1) + ": " + parsed_line)
        }
    }
}

// Main entry point
flow main() {
    let target_log: string = "system_events.txt"
    let secret_key: string = "NOVA2026"

    parse_log_file(target_log, secret_key)
}
