TOOLCHAIN_PREFIX ?=
WLA_65816 := $(TOOLCHAIN_PREFIX)wla-65816
WLALINK   := $(TOOLCHAIN_PREFIX)wlalink

BUILD_DIR := build
SRC_DIR   := src
TARGET    := $(BUILD_DIR)/kagerou_switchboard.sfc

.PHONY: all clean linkfile

all: $(TARGET)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

linkfile: | $(BUILD_DIR)
	@printf "[objects]\n$(BUILD_DIR)/main.obj\n" > $(BUILD_DIR)/linkfile

$(BUILD_DIR)/main.obj: $(SRC_DIR)/main.asm $(SRC_DIR)/header.inc $(SRC_DIR)/palette.inc $(SRC_DIR)/levels.inc $(SRC_DIR)/audio_bank.inc $(SRC_DIR)/apu_upload.inc | $(BUILD_DIR)
	$(WLA_65816) -o $(BUILD_DIR)/main.obj $(SRC_DIR)/main.asm

$(TARGET): $(BUILD_DIR)/main.obj linkfile
	$(WLALINK) -r $(BUILD_DIR)/linkfile $(TARGET)

clean:
	rm -rf $(BUILD_DIR)
