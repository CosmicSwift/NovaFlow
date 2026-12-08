# NovaFlow DataFlow Build Configuration
SHELL := /bin/bash

# Directories
SRC_DIR   := src
BUILD_DIR := build
DIST_DIR  := dist

# Compiler & Flags (Assumes novaflow-cli is in your PATH)
NF_COMPILER := novaflow
NF_FLAGS    := --mode=dataflow --strict --optimize

# File Discovery
SOURCES := $(wildcard $(SRC_DIR)/*.datflow)
OBJECTS := $(patsubst $(SRC_DIR)/%.datflow,$(BUILD_DIR)/%.nfb,$(SOURCES))
BUNDLE  := $(DIST_DIR)/pipeline.datflow.bundle

# Default target
.PHONY: all
all: check build bundle

# 1. Validate syntax of all .datflow files
.PHONY: check
check:
	@echo "[NovaFlow] Validating .datflow syntax..."
	@for file in $(SOURCES); do \
		$(NF_COMPILER) check "$$file" || exit 1; \
	done

# 2. Compile individual .datflow files into NovaFlow bytecode (.nfb)
$(BUILD_DIR)/%.nfb: $(SRC_DIR)/%.datflow | $(BUILD_DIR)
	@echo "[NovaFlow] Compiling $< -> $@"
	@$(NF_COMPILER) compile $(NF_FLAGS) -i "$<" -o "$@"

.PHONY: build
build: $(OBJECTS)

# 3. Package compiled dataflows into a single executable bundle
.PHONY: bundle
bundle: $(OBJECTS) | $(DIST_DIR)
	@echo "[NovaFlow] Packaging bundle -> $(BUNDLE)"
	@$(NF_COMPILER) pack $(OBJECTS) -o $(BUNDLE)

# 4. Run the main dataflow pipeline
.PHONY: run
run: build
	@echo "[NovaFlow] Executing dataflow..."
	@$(NF_COMPILER) run $(BUILD_DIR)/main.nfb

# Create necessary output directories
$(BUILD_DIR) $(DIST_DIR):
	@mkdir -p $@

# Clean build artifacts
.PHONY: clean
clean:
	@echo "[NovaFlow] Cleaning build and dist directories..."
	@rm -rf $(BUILD_DIR) $(DIST_DIR)
  
