ifeq (,$(filter help completion,$(MAKECMDGOALS)))
  XCODE_PATH := $(shell xcode-select -p)
  XCODE_TOOLCHAIN := $(XCODE_PATH)/Toolchains/XcodeDefault.xctoolchain
  CC := $(shell xcrun -find clang)
  SDKROOT ?= $(shell xcrun --show-sdk-path)
else
  CC := clang
  SDKROOT :=
endif

# Flags & Paths
CFLAGS = -Wall -Wextra -O2 -fobjc-arc -isysroot $(SDKROOT) \
    -iframework $(SDKROOT)/System/Library/Frameworks \
    -F/System/Library/PrivateFrameworks -IZKSwizzle
ARCHS = -arch x86_64 -arch arm64 -arch arm64e
FRAMEWORKS = -framework Foundation -framework AppKit -framework QuartzCore -framework Cocoa -framework CoreFoundation

PROJECT = altcore
DYLIB_NAME = lib$(PROJECT).dylib
BUILD_DIR = build
SOURCE_DIR = src
INSTALL_DIR = /var/ammonia/core/tweaks
APP_INSTALL_DIR = /var/ammonia/core/gui/AltCore/Applications

# Sources
DYLIB_SOURCES = $(SOURCE_DIR)/altcore/AltCore.m

NOTESIES_SOURCES = $(SOURCE_DIR)/notesies/main.m \
                   $(SOURCE_DIR)/notesies/NotesiesAppDelegate.m \
                   $(SOURCE_DIR)/notesies/NotesiesDocument.m \
                   $(SOURCE_DIR)/notesies/NotesiesWindowController.m

DYLIB_OBJECTS = $(DYLIB_SOURCES:%.m=$(BUILD_DIR)/%.o)
NOTESIES_OBJECTS = $(NOTESIES_SOURCES:%.m=$(BUILD_DIR)/%.o)

DYLIB_FLAGS = -dynamiclib -install_name @rpath/$(DYLIB_NAME) \
              -compatibility_version 1.0.0 -current_version 1.0.0

# Targets
all: clean $(BUILD_DIR)/$(DYLIB_NAME) notesies coverflow ## Build dylib, Notesies, and FlowFinder

$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)/ZKSwizzle
	@mkdir -p $(BUILD_DIR)/src/sharpener $(BUILD_DIR)/src/altcore $(BUILD_DIR)/src/notesies

$(BUILD_DIR)/%.o: %.m | $(BUILD_DIR)
	@mkdir -p $(dir $@)
	@$(CC) $(CFLAGS) $(ARCHS) -c $< -o $@

$(BUILD_DIR)/$(DYLIB_NAME): $(DYLIB_OBJECTS)
	@$(CC) $(CFLAGS) $(ARCHS) -dynamiclib -install_name @executable_path/../Frameworks/$(DYLIB_NAME) -framework Foundation -framework AppKit -framework QuartzCore -framework UniformTypeIdentifiers $(DYLIB_OBJECTS) -o $@
	@codesign -f -s - $@
	@echo "Built $(DYLIB_NAME)"

notesies: $(NOTESIES_OBJECTS) ## Build Notesies.app
	@mkdir -p Applications/Notesies.app/Contents/MacOS
	@cp $(SOURCE_DIR)/notesies/Info.plist Applications/Notesies.app/Contents/
	@$(CC) $(CFLAGS) $(ARCHS) -framework Cocoa -framework QuartzCore -framework UniformTypeIdentifiers $(NOTESIES_OBJECTS) -o Applications/Notesies.app/Contents/MacOS/Notesies
	@codesign -f -s - --entitlements $(SOURCE_DIR)/notesies/Notesies.entitlements Applications/Notesies.app/Contents/MacOS/Notesies 2>/dev/null || codesign -f -s - Applications/Notesies.app/Contents/MacOS/Notesies
	@echo "Built Notesies.app"

coverflow: ## Copy pre-built FlowFinder from /Applications
	@mkdir -p Applications
	@rm -rf Applications/FlowFinder.app
	@cp -af /Applications/FlowFinder.app Applications/FlowFinder.app
	@chmod -R +w Applications/FlowFinder.app
	@codesign -f -s - Applications/FlowFinder.app
	@echo "Copied FlowFinder.app"

textedit: notesies ## Alias for Notesies

finder: coverflow ## Alias for FlowFinder

install: $(BUILD_DIR)/$(DYLIB_NAME) notesies coverflow ## Install dylib and apps
	@sudo mkdir -p $(INSTALL_DIR)
	@sudo install -m 755 $(BUILD_DIR)/$(DYLIB_NAME) $(INSTALL_DIR)
	@if [ -f lib$(PROJECT).dylib.whitelist ]; then \
		sudo cp lib$(PROJECT).dylib.whitelist $(INSTALL_DIR)/; \
		sudo chmod 644 $(INSTALL_DIR)/lib$(PROJECT).dylib.whitelist; \
	fi
	@echo "Installed AltCore core components."
	@make install_apps

install_apps: ## Install Notesies and FlowFinder to target
	@sudo mkdir -p $(APP_INSTALL_DIR)
	@sudo rm -rf $(APP_INSTALL_DIR)/Notesies.app
	@sudo cp -R Applications/Notesies.app $(APP_INSTALL_DIR)
	@sudo rm -rf $(APP_INSTALL_DIR)/FlowFinder.app
	@sudo cp -R Applications/FlowFinder.app $(APP_INSTALL_DIR)
	@echo "Installed Notesies.app and FlowFinder.app to $(APP_INSTALL_DIR)"

test: install ## Install and force restart TextEdit and Finder
	@echo "Restarting targets..."
	@killall TextEdit 2>/dev/null || true
	@killall Finder 2>/dev/null || true
	@sleep 2
	@open -a "Finder"
	@open -a "TextEdit"
	@echo "Waiting for apps to launch..."
	@sleep 3
	@echo "Verifying installation paths..."
	@ls -la $(APP_INSTALL_DIR)/Notesies.app/Contents/MacOS/Notesies || echo "MISSING Notesies"
	@ls -la $(APP_INSTALL_DIR)/FlowFinder.app/Contents/MacOS/FlowFinder || echo "MISSING FlowFinder"
	@echo "Checking for logs..."
	@log show --predicate '(process == "TextEdit" || process == "Finder" || process == "Notesies" || process == "FlowFinder") && eventMessage contains "AltCore"' --last 1m || true
	@echo "Trying to cat logs from TextEdit/Finder containers..."
	@find ~/Library/Containers/com.apple.TextEdit/Data/tmp -name "AltCore.log" -exec cat {} + 2>/dev/null || echo "No TextEdit log"
	@find ~/Library/Containers/com.apple.finder/Data/tmp -name "AltCore.log" -exec cat {} + 2>/dev/null || echo "No Finder log"
	@echo "Done."

clean: ## Clean build artifacts
	@rm -rf $(BUILD_DIR)
	@rm -rf Applications

uninstall: ## Uninstall installed components
	@sudo rm -f $(INSTALL_DIR)/$(DYLIB_NAME)
	@sudo rm -f $(INSTALL_DIR)/lib$(PROJECT).dylib.whitelist
	@sudo rm -rf $(APP_INSTALL_DIR)/Notesies.app
	@sudo rm -rf $(APP_INSTALL_DIR)/FlowFinder.app
	@echo "Uninstalled AltCore."

help: ## Show help
	@grep -E '^[a-zA-Z0-9_.-]+:.*##' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*##"}; {printf "  %-20s %s\n", $$1, $$2}'

.PHONY: all clean install test uninstall help notesies textedit finder coverflow
