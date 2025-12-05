SRC_DIR := src
BUILD_DIR := build

APP_NAME := app

all: $(BUILD_DIR)/app

clean:
	rm -rf $(BUILD_DIR)

$(BUILD_DIR)/$(APP_NAME): $(SRC_DIR)/main.s
	@mkdir -p $(BUILD_DIR)
	fasm $(SRC_DIR)/main.s $(BUILD_DIR)/$(APP_NAME)

dbg: $(BUILD_DIR)/$(APP_NAME)
	fdbg $(BUILD_DIR)/$(APP_NAME)

run: $(BUILD_DIR)/$(APP_NAME)
	$(BUILD_DIR)/$(APP_NAME)

.PHONY: all clean dbg
