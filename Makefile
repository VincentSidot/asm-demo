SRC_DIR := src
BUILD_DIR := build

APP_NAME := app
LIB_NAME := lib.o

all: $(BUILD_DIR)/$(APP_NAME) $(BUILD_DIR)/$(LIB_NAME)

clean:
	rm -rf $(BUILD_DIR)

$(BUILD_DIR)/$(APP_NAME): $(SRC_DIR)/main.s $(SRC_DIR)/sys.s
	@mkdir -p $(BUILD_DIR)
	fasm $(SRC_DIR)/main.s $(BUILD_DIR)/$(APP_NAME)

$(BUILD_DIR)/$(LIB_NAME): $(SRC_DIR)/lib.s ${SRC_DIR}/sys.s
	@mkdir -p $(BUILD_DIR)
	fasm $(SRC_DIR)/lib.s $(BUILD_DIR)/$(LIB_NAME)

dbg: $(BUILD_DIR)/$(APP_NAME)
	fdbg $(BUILD_DIR)/$(APP_NAME)

run: $(BUILD_DIR)/$(APP_NAME)
	$(BUILD_DIR)/$(APP_NAME)

.PHONY: all clean dbg test

# Test target
test: $(BUILD_DIR)/$(LIB_NAME)
	cd tests && $(MAKE) run

.PHONY: test dbg run
