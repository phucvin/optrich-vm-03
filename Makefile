CXX         := g++
CXXFLAGS    := -std=c++20 -O3 -Wall -Wextra -Wpedantic -Iinclude
DEBUG_FLAGS := -std=c++20 -g -O1 -fsanitize=address,undefined -Wall -Wextra -Wpedantic -Iinclude

BUILD_DIR := build
CORE_SRCS := src/memory_store.cpp src/sexpr.cpp src/wat_parser.cpp src/compiler.cpp src/vm.cpp
CORE_OBJS := $(patsubst src/%.cpp,$(BUILD_DIR)/%.o,$(CORE_SRCS))

.PHONY: all test test-phase1 test-phase2 examples test-asan clean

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

test: test-phase1 test-phase2 examples

examples: $(BUILD_DIR)/optrich
	@echo "=== Verifying examples against .expected.txt ==="
	@for f in examples/*.wat; do \
		exp="$${f%.wat}.expected.txt"; \
		if [ ! -f "$$exp" ]; then continue; fi; \
		case "$$f" in \
			*.trap.wat) \
				out=$$(./$(BUILD_DIR)/optrich "$$f" main 2>&1); \
				rc=$$?; \
				if [ $$rc -eq 0 ]; then \
					echo "FAIL $$f: expected non-zero trap exit"; exit 1; \
				fi; \
				printf '%s\n' "$$out" | diff -u "$$exp" - || { echo "FAIL $$f"; exit 1; }; \
				echo "PASS $$f (trap)"; \
				;; \
			*) \
				./$(BUILD_DIR)/optrich "$$f" main | diff -u "$$exp" - || { echo "FAIL $$f"; exit 1; }; \
				echo "PASS $$f"; \
				;; \
		esac; \
	done

test-asan: | $(BUILD_DIR)
	$(CXX) $(DEBUG_FLAGS) tests/test_memory_store.cpp src/memory_store.cpp -o $(BUILD_DIR)/test_memory_store_asan
	./$(BUILD_DIR)/test_memory_store_asan
	$(CXX) $(DEBUG_FLAGS) tests/test_wat_vm.cpp $(CORE_SRCS) -o $(BUILD_DIR)/test_wat_vm_asan
	./$(BUILD_DIR)/test_wat_vm_asan

clean:
	rm -rf $(BUILD_DIR)
