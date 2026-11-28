#include "optrich/llvm2wat.hpp"
#include "optrich/llvm_parser.hpp"
#include "optrich/types.hpp"

#include <fstream>
#include <iostream>
#include <sstream>
#include <string>

namespace {

std::string readFileText(const std::string& path) {
    std::ifstream in(path);
    if (!in) {
        throw std::runtime_error("cannot open input file: " + path);
    }
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

void printUsage(const char* prog) {
    std::cerr << "Usage: " << prog
              << " <input.ll> [-o <output.wat|output.wasm>] [--emit-wasm|-b]"
              << " [-L <dir>]... [--import <sym>=<mod>]... [--link-ll <mod>=<dep.ll>]...\n";
}

} // namespace

int main(int argc, char** argv) {
    if (argc < 2) {
        printUsage(argv[0]);
        return 1;
    }

    std::string inputPath;
    std::string outputPath;
    bool emitWasm = false;
    optrich::Llvm2WatOptions opts;

    try {
        for (int i = 1; i < argc; ++i) {
            std::string arg = argv[i];
            if (arg == "-o" && i + 1 < argc) {
                outputPath = argv[++i];
            } else if (arg == "--emit-wasm" || arg == "-b") {
                emitWasm = true;
            } else if (arg == "--import" && i + 1 < argc) {
                std::string spec = argv[++i];
                size_t eq = spec.find('=');
                if (eq == std::string::npos) {
                    throw std::runtime_error("bad --import spec (expected sym=mod): " + spec);
                }
                opts.importMap[spec.substr(0, eq)] = spec.substr(eq + 1);
            } else if ((arg == "-L" || arg == "--link-dir") && i + 1 < argc) {
                optrich::registerDirectoryLlvmExports(argv[++i], opts.importMap);
            } else if (arg == "--link-ll" && i + 1 < argc) {
                std::string spec = argv[++i];
                size_t eq = spec.find('=');
                if (eq == std::string::npos) {
                    throw std::runtime_error("bad --link-ll spec (expected mod=dep.ll): " + spec);
                }
                std::string modName = spec.substr(0, eq);
                std::string depPath = spec.substr(eq + 1);
                auto depMod = optrich::parseLlvmIr(readFileText(depPath));
                optrich::registerModuleExports(depMod, modName, opts.importMap);
            } else if (arg == "--default-import-module" && i + 1 < argc) {
                opts.defaultImportModule = argv[++i];
            } else if (arg == "-h" || arg == "--help") {
                printUsage(argv[0]);
                return 0;
            } else if (inputPath.empty()) {
                inputPath = arg;
            } else {
                throw std::runtime_error("unexpected argument: " + arg);
            }
        }

        if (inputPath.empty()) {
            printUsage(argv[0]);
            return 1;
        }

        std::string ir = readFileText(inputPath);
        if (!emitWasm && outputPath.ends_with(".wasm")) {
            emitWasm = true;
        }

        if (emitWasm) {
            std::vector<uint8_t> wasm = optrich::compileLlvmIrTextToWasm(ir, opts);
            if (outputPath.empty()) {
                std::cout.write(reinterpret_cast<const char*>(wasm.data()),
                                static_cast<std::streamsize>(wasm.size()));
            } else {
                std::ofstream out(outputPath, std::ios::binary);
                if (!out) {
                    throw std::runtime_error("cannot open output file: " + outputPath);
                }
                out.write(reinterpret_cast<const char*>(wasm.data()),
                          static_cast<std::streamsize>(wasm.size()));
            }
        } else {
            std::string wat = optrich::compileLlvmIrTextToWat(ir, opts);
            if (outputPath.empty()) {
                std::cout << wat;
            } else {
                std::ofstream out(outputPath);
                if (!out) {
                    throw std::runtime_error("cannot open output file: " + outputPath);
                }
                out << wat;
            }
        }
        return 0;
    } catch (const optrich::CompileError& e) {
        std::cerr << "CompileError: " << e.what() << "\n";
        return 1;
    } catch (const std::exception& e) {
        std::cerr << "Error: " << e.what() << "\n";
        return 1;
    }
}
