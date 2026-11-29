CXX         := g++
CXXFLAGS    := -std=c++20 -O3 -Wall -Wextra -Wpedantic -Iinclude
DEBUG_FLAGS := -std=c++20 -g -O1 -fsanitize=address,undefined -Wall -Wextra -Wpedantic -Iinclude

BUILD_DIR := build
CORE_SRCS := src/memory_store.cpp src/sexpr.cpp src/wat_parser.cpp src/compiler.cpp src/wasm_binary.cpp src/minify.cpp src/jit.cpp src/vm.cpp src/runtime.cpp
CORE_OBJS := $(patsubst src/%.cpp,$(BUILD_DIR)/%.o,$(CORE_SRCS))
LLVM_SRCS := src/llvm_parser.cpp src/llvm2wat.cpp src/binaryen_opt.cpp
LLVM_OBJS := $(patsubst src/%.cpp,$(BUILD_DIR)/%.o,$(LLVM_SRCS))

.PHONY: all llvm2wat wasm test test-phase1 test-phase2 test-phase3 test-jit test-llvm2wat regen-ll regen-wat examples bench bench-llvm2wat bench-lang test-asan clean

all: $(BUILD_DIR)/optrich $(BUILD_DIR)/llvm2wat wasm

llvm2wat: $(BUILD_DIR)/llvm2wat

wasm: $(BUILD_DIR)/test_llvm2wat
	./$(BUILD_DIR)/test_llvm2wat --emit-wasm

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

HEADERS := $(wildcard include/optrich/*.hpp)

$(BUILD_DIR)/%.o: src/%.cpp $(HEADERS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) -c $< -o $@

$(BUILD_DIR)/optrich: src/main.cpp $(CORE_OBJS) $(LLVM_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/llvm2wat: src/llvm2wat_main.cpp $(CORE_OBJS) $(LLVM_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/test_llvm2wat: tests/test_llvm2wat.cpp $(CORE_OBJS) $(LLVM_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) -pthread $^ -o $@

$(BUILD_DIR)/test_memory_store: tests/test_memory_store.cpp $(BUILD_DIR)/memory_store.o | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/test_wat_vm: tests/test_wat_vm.cpp $(CORE_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/test_runtime: tests/test_runtime.cpp $(CORE_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/test_jit: tests/test_jit.cpp $(CORE_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/bench_vm: benchmarks/bench_vm.cpp $(CORE_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/bench_llvm2wat: benchmarks/bench_llvm2wat.cpp $(CORE_OBJS) $(LLVM_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/bench_lang: benchmarks/lang_compare/bench_lang.cpp $(CORE_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(BUILD_DIR)/example_shared_buffer: examples/11_host_shared_buffer/host_demo.cpp $(CORE_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@

test-phase1: $(BUILD_DIR)/test_memory_store
	./$(BUILD_DIR)/test_memory_store

test-phase2: $(BUILD_DIR)/test_wat_vm
	./$(BUILD_DIR)/test_wat_vm

test-phase3: $(BUILD_DIR)/test_runtime
	./$(BUILD_DIR)/test_runtime

test-jit: $(BUILD_DIR)/test_jit
	./$(BUILD_DIR)/test_jit

test-llvm2wat: $(BUILD_DIR)/test_llvm2wat
	./$(BUILD_DIR)/test_llvm2wat

regen-ll:
	bash scripts/regen_ll.sh

regen-wat: $(BUILD_DIR)/test_llvm2wat
	./$(BUILD_DIR)/test_llvm2wat --regen

test: test-phase1 test-phase2 test-phase3 test-jit test-llvm2wat examples

examples: $(BUILD_DIR)/optrich $(BUILD_DIR)/example_shared_buffer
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
	@for main in examples/*/main.wat; do \
		dir=$$(dirname "$$main"); \
		exp="$$dir/expected.txt"; \
		if [ ! -f "$$exp" ]; then continue; fi; \
		./$(BUILD_DIR)/optrich "$$main" main | diff -u "$$exp" - || { echo "FAIL $$dir"; exit 1; }; \
		echo "PASS $$dir"; \
	done
	@./$(BUILD_DIR)/example_shared_buffer | diff -u examples/11_host_shared_buffer/expected.txt - || { echo "FAIL examples/11_host_shared_buffer"; exit 1; }
	@echo "PASS examples/11_host_shared_buffer"

bench: $(BUILD_DIR)/bench_vm
	./$(BUILD_DIR)/bench_vm

bench-llvm2wat: $(BUILD_DIR)/bench_llvm2wat
	./$(BUILD_DIR)/bench_llvm2wat

bench-lang: $(BUILD_DIR)/llvm2wat $(BUILD_DIR)/bench_lang
	bash benchmarks/lang_compare/run.sh

test-asan: | $(BUILD_DIR)
	$(CXX) $(DEBUG_FLAGS) tests/test_memory_store.cpp src/memory_store.cpp -o $(BUILD_DIR)/test_memory_store_asan
	./$(BUILD_DIR)/test_memory_store_asan
	$(CXX) $(DEBUG_FLAGS) tests/test_wat_vm.cpp $(CORE_SRCS) -o $(BUILD_DIR)/test_wat_vm_asan
	./$(BUILD_DIR)/test_wat_vm_asan
	$(CXX) $(DEBUG_FLAGS) tests/test_runtime.cpp $(CORE_SRCS) -o $(BUILD_DIR)/test_runtime_asan
	./$(BUILD_DIR)/test_runtime_asan

clean:
	rm -rf $(BUILD_DIR)
	find examples -name '*.wasm' -delete
