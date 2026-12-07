# NovaFlow Object Notation (.nfon) Build System
PYTHON      := python3
SRC_DIR     := src
BUILD_DIR   := build
NFON_FILES  := $(wildcard $(SRC_DIR)/*.nfon)
JSON_SRCS   := $(wildcard $(SRC_DIR)/*.json)
OUT_NFON    := $(patsubst $(SRC_DIR)/%.json,$(BUILD_DIR)/%.nfon,$(JSON_SRCS))
OUT_JSON    := $(patsubst $(SRC_DIR)/%.nfon,$(BUILD_DIR)/%.json,$(NFON_FILES))

.PHONY: all init validate compile to-json clean help

all: init validate compile to-json

# Initialize directories and a sample .nfon file if none exist
init:
	@mkdir -p $(SRC_DIR) $(BUILD_DIR)
	@if [ ! -f $(SRC_DIR)/config.nfon ]; then \
		printf '# NovaFlow Object Notation\napp_name::str = "NovaFlow"\nversion::float = 1.0\nenabled::bool = true\n' > $(SRC_DIR)/config.nfon; \
		echo "[INIT] Created $(SRC_DIR)/config.nfon"; \
	fi

# Validate syntax of all .nfon files (checks for :: type tags and = assignments)
validate:
	@echo "[VALIDATE] Checking .nfon syntax..."
	@$(PYTHON) -c 'import glob, sys; \
	files = glob.glob("$(SRC_DIR)/*.nfon"); \
	errors = 0; \
	[print(f"Syntax error in {f}:{i+1} -> {l.strip()}") or (errors := errors + 1) \
	 for f in files for i, l in enumerate(open(f)) \
	 if l.split("#")[0].strip() and l.split("#")[0].strip() != "}" and ("=" not in l or "::" not in l.split("=")[0])]; \
	sys.exit(1 if errors else 0)'
	@echo "[OK] All .nfon files valid."

# Build .nfon files from .json sources
compile: $(OUT_NFON)

$(BUILD_DIR)/%.nfon: $(SRC_DIR)/%.json
	@echo "[BUILD] $< -> $@"
	@$(PYTHON) -c 'import json, sys; \
	data = json.load(open(sys.argv[1])); \
	tag = lambda v: "bool" if isinstance(v, bool) else ("int" if isinstance(v, int) else ("float" if isinstance(v, float) else ("list" if isinstance(v, list) else ("obj" if isinstance(v, dict) else "str")))); \
	fmt = lambda v: str(v).lower() if isinstance(v, bool) else (json.dumps(v) if isinstance(v, (list, str)) else str(v)); \
	out = [f"{k}::{tag(v)} = {fmt(v)}" for k, v in data.items()]; \
	open(sys.argv[2], "w").write("# Generated NFON\n" + "\n".join(out) + "\n")' $< $@

# Export .nfon files into .json for interoperability
to-json: $(OUT_JSON)

$(BUILD_DIR)/%.json: $(SRC_DIR)/%.nfon
	@echo "[EXPORT] $< -> $@"
	@$(PYTHON) -c 'import json, sys; \
	res = {}; \
	[res.update({l.split("::")[0].strip(): json.loads(l.split("=", 1)[1].strip())}) \
	 for l in open(sys.argv[1]) if l.split("#")[0].strip() and "=" in l and "{" not in l and "}" not in l]; \
	open(sys.argv[2], "w").write(json.dumps(res, indent=2) + "\n")' $< $@

# Remove generated build artifacts
clean:
	@rm -rf $(BUILD_DIR)
	@echo "[CLEAN] Removed $(BUILD_DIR)/"

help:
	@echo "NovaFlow Object Notation (.nfon) Makefile Targets:"
	@echo "  make init      - Create src/ and sample config.nfon"
	@echo "  make validate  - Lint .nfon files for valid ::type = value syntax"
	@echo "  make compile   - Convert src/*.json into build/*.nfon"
	@echo "  make to-json   - Export src/*.nfon into build/*.json"
	@echo "  make clean     - Delete build directory"
  
