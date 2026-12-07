# ==============================================================================
# NovaFlow (.nf) Build System Makefile
# Compiles, lints, highlights, and packages .nf cosmic stream source files
# ==============================================================================

PROJECT_NAME    := yourname_app
VERSION         := 1.0.0
EXT             := .nvf

# Directories
SRC_DIR         := src
BUILD_DIR       := build
OBJ_DIR         := $(BUILD_DIR)/obj
DIST_DIR        := $(BUILD_DIR)/dist
TOOLS_DIR       := tools

# Toolchain & Runtime Scripts
PYTHON          := python3
LUA             := lua
LINTER          := $(TOOLS_DIR)/novaflow_lint.lua
HIGHLIGHTER     := $(TOOLS_DIR)/novaflow_color.py
NF_COMPILER     := $(TOOLS_DIR)/nfc.py

# Compiler & Build Flags
NF_FLAGS        := --optimize --stream-mode --strict
TAR_FLAGS       := -czf

# Source & Target Discovery
NF_SOURCES      := $(wildcard $(SRC_DIR)/*$(EXT))
NF_OBJECTS      := $(patsubst $(SRC_DIR)/%$(EXT),$(OBJ_DIR)/%.nfo,$(NF_SOURCES))
TARGET_BUNDLE   := $(DIST_DIR)/$(PROJECT_NAME)-$(VERSION).nfb
ARCHIVE_PKG     := $(DIST_DIR)/$(PROJECT_NAME)-$(VERSION).tar.gz

# Terminal Colors
C_CYAN          := \033[1;36m
C_GREEN         := \033[1;32m
C_YELLOW        := \033[1;33m
C_RESET         := \033[0m

.PHONY: all setup lint highlight compile package run clean stats help

all: setup lint compile package

setup:
	@mkdir -p $(OBJ_DIR) $(DIST_DIR)
	@printf "$(C_CYAN)[SETUP]$(C_RESET) Build directories initialized.\n"

lint:
	@printf "$(C_YELLOW)[LINT]$(C_RESET) Running Lua syntax validator on $(EXT) files...\n"
	@for file in $(NF_SOURCES); do \
		$(LUA) $(LINTER) "$$file" || exit 1; \
	done

highlight:
	@printf "$(C_CYAN)[COLOR]$(C_RESET) Rendering 100-color syntax preview...\n"
	@for file in $(NF_SOURCES); do \
		$(PYTHON) $(HIGHLIGHTER) "$$file"; \
	done

compile: setup $(NF_OBJECTS)
	@printf "$(C_GREEN)[LINK]$(C_RESET) Linking object streams into $(TARGET_BUNDLE)...\n"
	@cat $(NF_OBJECTS) > $(TARGET_BUNDLE)

$(OBJ_DIR)/%.nfo: $(SRC_DIR)/%$(EXT)
	@printf "$(C_CYAN)[BUILD]$(C_RESET) Compiling $< -> $@\n"
	@$(PYTHON) $(NF_COMPILER) $(NF_FLAGS) "$<" -o "$@"

package: compile
	@printf "$(C_GREEN)[PKG]$(C_RESET) Creating release archive $(ARCHIVE_PKG)...\n"
	@tar $(TAR_FLAGS) $(ARCHIVE_PKG) -C $(DIST_DIR) $(notdir $(TARGET_BUNDLE))

run: compile
	@printf "$(C_GREEN)[RUN]$(C_RESET) Executing NovaFlow bundle $(TARGET_BUNDLE)...\n"
	@$(PYTHON) $(NF_COMPILER) --exec $(TARGET_BUNDLE)

stats:
	@printf "$(C_CYAN)[STATS]$(C_RESET) NovaFlow Source Metrics (Lines & Bytes):\n"
	@wc -l -c $(NF_SOURCES)

clean:
	@printf "$(C_YELLOW)[CLEAN]$(C_RESET) Removing $(BUILD_DIR) artifacts...\n"
	@rm -rf $(BUILD_DIR)

help:
	@echo "NovaFlow (.nf) Makefile Targets:"
	@echo "  all       - Setup, lint, compile, and package .nf files"
	@echo "  lint      - Validate syntax with Lua red-error detector"
	@echo "  highlight - Preview code using 100-color Python highlighter"
	@echo "  compile   - Build .nfo objects and link into .nfb bundle"
	@echo "  package   - Compress final bundle into .tar.gz release"
  
