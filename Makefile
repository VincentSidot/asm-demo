SRC_DIR := src
BUILD_DIR := build


all: $(BUILD_DIR)/app

clean:
	rm -rf $(BUILD_DIR)

$(BUILD_DIR)/app: $(SRC_DIR)/main.s
	@mkdir -p $(BUILD_DIR)
	fasm $(SRC_DIR)/main.s $(BUILD_DIR)/app

.PHONY: all clean
