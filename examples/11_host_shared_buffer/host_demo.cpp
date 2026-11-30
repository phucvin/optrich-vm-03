#include "optrich/runtime.hpp"

#include <cstdint>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

using namespace optrich;

static std::string readFile(const char* path) {
    std::ifstream in(path);
    if (!in) throw std::runtime_error(std::string("cannot open ") + path);
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

static TypedValue packPtr(HandleId h, uint32_t off = 0) {
    return TypedValue::i64(static_cast<int64_t>((static_cast<uint64_t>(h) << 32) | off));
}

int main() {
    Runtime rt;
    rt.registerHostFuncs(std::cout);

    auto& proc = rt.instantiateWat("processor", readFile("examples/11_host_shared_buffer/processor.wat"));

    // Pre-existing host buffers (no copy into VM heap)
    const std::string inputStr = "optrich zero-copy!";
    std::vector<uint8_t> outputBuf(inputStr.size(), 0);

    HandleId inHandle = rt.memory().attachExternalReadOnly(
        reinterpret_cast<const uint8_t*>(inputStr.data()),
        static_cast<uint32_t>(inputStr.size()));
    HandleId outHandle = rt.memory().attachExternal(
        outputBuf.data(),
        static_cast<uint32_t>(outputBuf.size()),
        false);

    // Guest reads host read-only input and writes directly into host outputBuf
    auto res = proc.invoke("to_upper_and_sum", {packPtr(inHandle), packPtr(outHandle)});
    std::string hostView(outputBuf.begin(), outputBuf.end());
    std::cout << "host_view: " << hostView << "\n";
    std::cout << "checksum: " << res[0].val.i32 << "\n";

    // Writing to read-only host buffer traps cleanly
    try {
        proc.invoke("try_write", {packPtr(inHandle)});
    } catch (const TrapError& e) {
        std::cout << "ro_write_trap: " << e.what() << "\n";
    }

    // Guest attempting ptr.free on host-owned buffer traps cleanly
    try {
        proc.invoke("try_free", {packPtr(outHandle)});
    } catch (const TrapError& e) {
        std::cout << "guest_free_trap: " << e.what() << "\n";
    }

    // Host detaches handles -> subsequent guest access traps cleanly without freeing host memory
    rt.memory().detachExternal(inHandle);
    rt.memory().detachExternal(outHandle);

    try {
        proc.invoke("try_read", {packPtr(inHandle)});
    } catch (const TrapError& e) {
        std::cout << "after_detach_trap: " << e.what() << "\n";
    }

    // Host buffer is still valid and intact
    std::cout << "host_intact: " << hostView << "\n";
    return 0;
}
