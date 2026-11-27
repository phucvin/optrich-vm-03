CXX         := g++
CXXFLAGS    := -std=c++20 -O3 -Wall -Wextra -Wpedantic -Iinclude
DEBUG_FLAGS := -std=c++20 -g -O1 -fsanitize=address,undefined -Wall -Wextra -Wpedantic -Iinclude

BUILD_DIR := build
CORE_SRCS := src/memory_store.cpp src/sexpr.cpp src/wat_parser.cpp src/compiler.cpp src/vm.cpp src/runtime.cpp src/wasm32_decoder.cpp src/wasm32_transpiler.cpp
CORE_OBJS := $(patsubst src/%.cpp,$(BUILD_DIR)/%.o,$(CORE_SRCS))

.PHONY: all test test-phase1 test-phase2 test-phase3 test-phase4 examples bench test-asan clean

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

$(BUILD_DIR)/test_runtime: tests/test_runtime.cpp $(CORE_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/test_wasm32: tests/test_wasm32.cpp $(CORE_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/bench_vm: benchmarks/bench_vm.cpp $(CORE_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

test-phase1: $(BUILD_DIR)/test_memory_store
	./$(BUILD_DIR)/test_memory_store

test-phase2: $(BUILD_DIR)/test_wat_vm
	./$(BUILD_DIR)/test_wat_vm

test-phase3: $(BUILD_DIR)/test_runtime
	./$(BUILD_DIR)/test_runtime

test-phase4: $(BUILD_DIR)/test_wasm32
	./$(BUILD_DIR)/test_wasm32

test: test-phase1 test-phase2 test-phase3 test-phase4 examples

examples: $(BUILD_DIR)/optrich
	@echo "=== Verifying single-module examples against .expected.txt ==="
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
	@echo "=== Verifying multi-module examples against expected.txt ==="
	@for m in examples/*/modules.txt; do \
		dir=$$(dirname "$$m"); \
		exp="$$dir/expected.txt"; \
		links=""; \
		while IFS= read -r line; do \
			[ -z "$$line" ] && continue; \
			name="$${line%%=*}"; \
			file="$${line#*=}"; \
			links="$$links --link $$name=$$dir/$$file"; \
		done < "$$m"; \
		main_file="$$dir/main.wat"; \
		entry="main"; \
		if [ -f "$$dir/main.wasm" ]; then main_file="$$dir/main.wasm"; entry="run"; fi; \
		./$(BUILD_DIR)/optrich $$links "$$main_file" "$$entry" | diff -u "$$exp" - || { echo "FAIL $$dir"; exit 1; }; \
		echo "PASS $$dir"; \
	done

bench: $(BUILD_DIR)/bench_vm
	./$(BUILD_DIR)/bench_vm

test-asan: | $(BUILD_DIR)
	$(CXX) $(DEBUG_FLAGS) tests/test_memory_store.cpp src/memory_store.cpp -o $(BUILD_DIR)/test_memory_store_asan
	./$(BUILD_DIR)/test_memory_store_asan
	$(CXX) $(DEBUG_FLAGS) tests/test_wat_vm.cpp $(CORE_SRCS) -o $(BUILD_DIR)/test_wat_vm_asan
	./$(BUILD_DIR)/test_wat_vm_asan
	$(CXX) $(DEBUG_FLAGS) tests/test_runtime.cpp $(CORE_SRCS) -o $(BUILD_DIR)/test_runtime_asan
	./$(BUILD_DIR)/test_runtime_asan
	$(CXX) $(DEBUG_FLAGS) tests/test_wasm32.cpp $(CORE_SRCS) -o $(BUILD_DIR)/test_wasm32_asan
	./$(BUILD_DIR)/test_wasm32_asan

clean:
	rm -rf $(BUILD_DIR)
