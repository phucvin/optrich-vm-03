CXX         := g++
CXXFLAGS    := -std=c++20 -O3 -Wall -Wextra -Wpedantic -Iinclude
DEBUG_FLAGS := -std=c++20 -g -O1 -fsanitize=address,undefined -Wall -Wextra -Wpedantic -Iinclude

BUILD_DIR := build
CORE_SRCS := src/memory_store.cpp src/sexpr.cpp src/wat_parser.cpp src/compiler.cpp src/vm.cpp
CORE_OBJS := $(patsubst src/%.cpp,$(BUILD_DIR)/%.o,$(CORE_SRCS))

.PHONY: all test test-phase1 test-phase2 test-asan clean

all: $(BUILD_DIR)/optrich

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/%.o: src/%.cpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) -c $< -o $@

$(BUILD_DIR)/optrich: src/main.cpp $(CORE_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/test_memory_store: tests/test_memory_store.cpp $(BUILD_DIR)/memory_store.o | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/test_wat_vm: tests/test_wat_vm.cpp $(CORE_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

test-phase1: $(BUILD_DIR)/test_memory_store
	./$(BUILD_DIR)/test_memory_store

test-phase2: $(BUILD_DIR)/test_wat_vm
	./$(BUILD_DIR)/test_wat_vm

test: test-phase1 test-phase2

test-asan: | $(BUILD_DIR)
	$(CXX) $(DEBUG_FLAGS) tests/test_memory_store.cpp src/memory_store.cpp -o $(BUILD_DIR)/test_memory_store_asan
	./$(BUILD_DIR)/test_memory_store_asan
	$(CXX) $(DEBUG_FLAGS) tests/test_wat_vm.cpp $(CORE_SRCS) -o $(BUILD_DIR)/test_wat_vm_asan
	./$(BUILD_DIR)/test_wat_vm_asan

clean:
	rm -rf $(BUILD_DIR)
