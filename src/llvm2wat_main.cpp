#include "segmem/llvm2wat.hpp"
#include "segmem/llvm_parser.hpp"
#include "segmem/minify.hpp"
#include "segmem/types.hpp"
#include "segmem/wasm_binary.hpp"

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <utility>
#include <vector>

namespace fs = std::filesystem;

namespace {

std::string readFileText(const std::string& path) {
    std::ifstream in(path, std::ios::binary);
    if (!in) {
        throw std::runtime_error("cannot open input file: " + path);
    }
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

void printUsage(const char* prog) {
    std::cerr << "Usage: " << prog
              << " <input.ll|input.bc> [-o <output.wat|output.wasm>] [--emit-wasm|-b]"
              << " [--binaryen|--no-binaryen] [--binaryen-opt <level>]"
              << " [--shared-rust-runtime|--no-shared-rust-runtime] [--internalize-std|--no-internalize-std]"
              << " [--mono-cache-dir <dir>] [--mono-min-insts <N>] [--warn-local-std] [--no-route-std-shards]"
              << " [--shorten-symbols [--max-sym-len <N>] [--hash-len <N>]]"
              << " [-L <dir>]... [--import <sym>=<mod>]... [--link-ll <mod>=<dep.ll|dep.bc>]...\n"
              << "       " << prog
              << " --minify-dir <in_dir> -o <out_dir> [--no-binaryen] [--entry <mod>] [--preserve-export <name>]...\n"
              << "       " << prog
              << " --shorten-dir <in_dir> -o <out_dir> [--no-binaryen] [--entry <mod>] [--max-sym-len <N>] [--hash-len <N>] [--preserve-export <name>]...\n"
              << "       " << prog
              << " --shard-std-dir <out_dir> <std_input.ll|std_input.bc> [--no-binaryen]\n";
}

} // namespace

int main(int argc, char** argv) {
    if (argc < 2) {
        printUsage(argv[0]);
        return 1;
    }

    std::string inputPath;
    std::string outputPath;
    std::string minifyDir;
    std::string shortenDir;
    std::string shardStdDir;
    bool emitWasm = false;
    bool shortenSymbols = false;
    segmem::Llvm2WatOptions opts;
    segmem::MinifyOptions minifyOpts;
    minifyOpts.entryModule = "main";
    segmem::ShortenOptions shortenOpts;
    shortenOpts.entryModule = "main";

    try {
        for (int i = 1; i < argc; ++i) {
            std::string arg = argv[i];
            if (arg == "-o" && i + 1 < argc) {
                outputPath = argv[++i];
            } else if (arg == "--emit-wasm" || arg == "-b") {
                emitWasm = true;
            } else if (arg == "--binaryen") {
                opts.optimizeWithBinaryen = true;
            } else if (arg == "--no-binaryen") {
                opts.optimizeWithBinaryen = false;
            } else if (arg == "--binaryen-opt" && i + 1 < argc) {
                opts.optimizeWithBinaryen = true;
                opts.binaryenOptLevel = argv[++i];
            } else if (arg == "--shared-rust-runtime" || arg == "--import-rust-alloc") {
                opts.sharedRustRuntime = true;
                opts.internalizeStd = true;
            } else if (arg == "--no-shared-rust-runtime") {
                opts.sharedRustRuntime = false;
            } else if (arg == "--internalize-std") {
                opts.internalizeStd = true;
            } else if (arg == "--no-internalize-std") {
                opts.internalizeStd = false;
            } else if (arg == "--mono-cache-dir" && i + 1 < argc) {
                opts.monoCacheDir = argv[++i];
            } else if (arg == "--mono-min-insts" && i + 1 < argc) {
                opts.monoMinInsts = static_cast<uint32_t>(std::stoul(argv[++i]));
            } else if (arg == "--warn-local-std") {
                opts.warnLocalStd = true;
            } else if (arg == "--route-std-shards") {
                opts.routeStdShards = true;
            } else if (arg == "--no-route-std-shards") {
                opts.routeStdShards = false;
            } else if (arg == "--minify-dir" && i + 1 < argc) {
                minifyDir = argv[++i];
            } else if (arg == "--shorten-dir" && i + 1 < argc) {
                shortenDir = argv[++i];
            } else if (arg == "--shard-std-dir" && i + 1 < argc) {
                shardStdDir = argv[++i];
            } else if (arg == "--shorten-symbols") {
                shortenSymbols = true;
                opts.shortenSymbols = true;
            } else if (arg == "--no-shorten-symbols") {
                opts.shortenSymbols = false;
            } else if (arg == "--max-sym-len" && i + 1 < argc) {
                uint32_t v = static_cast<uint32_t>(std::stoul(argv[++i]));
                shortenOpts.maxLen = v;
                opts.maxSymbolLen = v;
            } else if (arg == "--hash-len" && i + 1 < argc) {
                uint32_t v = static_cast<uint32_t>(std::stoul(argv[++i]));
                shortenOpts.hashLen = v;
                opts.symbolHashLen = v;
            } else if (arg == "--entry" && i + 1 < argc) {
                minifyOpts.entryModule = argv[++i];
                shortenOpts.entryModule = minifyOpts.entryModule;
            } else if (arg == "--preserve-export" && i + 1 < argc) {
                std::string sym = argv[++i];
                minifyOpts.preserveExports.insert(sym);
                shortenOpts.preserveExports.insert(sym);
            } else if (arg == "--import" && i + 1 < argc) {
                std::string spec = argv[++i];
                size_t eq = spec.find('=');
                if (eq == std::string::npos) {
                    throw std::runtime_error("bad --import spec (expected sym=mod): " + spec);
                }
                opts.importMap[spec.substr(0, eq)] = spec.substr(eq + 1);
            } else if ((arg == "-L" || arg == "--link-dir") && i + 1 < argc) {
                segmem::registerDirectoryLlvmExports(argv[++i], opts.importMap);
            } else if (arg == "--link-ll" && i + 1 < argc) {
                std::string spec = argv[++i];
                size_t eq = spec.find('=');
                if (eq == std::string::npos) {
                    throw std::runtime_error("bad --link-ll spec (expected mod=dep.ll): " + spec);
                }
                std::string modName = spec.substr(0, eq);
                std::string depPath = spec.substr(eq + 1);
                auto depMod = segmem::parseLlvmIr(readFileText(depPath));
                segmem::registerModuleExports(depMod, modName, opts.importMap);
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

        if (!minifyDir.empty()) {
            if (outputPath.empty()) {
                throw std::runtime_error("--minify-dir requires -o <out_dir>");
            }
            fs::create_directories(outputPath);
            segmem::registerDirectoryLlvmExports(minifyDir, opts.importMap, minifyOpts.entryModule);

            std::vector<fs::path> llFiles;
            for (const auto& entry : fs::directory_iterator(minifyDir)) {
                if (!entry.is_regular_file()) continue;
                auto ext = entry.path().extension();
                if (ext == ".ll" || ext == ".bc") {
                    llFiles.push_back(entry.path());
                }
            }
            std::sort(llFiles.begin(), llFiles.end());

            std::vector<std::pair<std::string, segmem::WatModule>> graph;
            for (const auto& p : llFiles) {
                std::string stem = p.stem().string();
                std::string wat = segmem::compileLlvmIrTextToWat(readFileText(p.string()), opts);
                graph.emplace_back(stem, segmem::parseWatModule(wat));
            }

            segmem::minifyWatGraph(graph, minifyOpts);
            for (const auto& [modName, watMod] : graph) {
                std::vector<uint8_t> wasm = segmem::encodeWatModuleToWasm(watMod);
                fs::path outFile = fs::path(outputPath) / (modName + ".wasm");
                std::ofstream out(outFile, std::ios::binary);
                if (!out) {
                    throw std::runtime_error("cannot open output file: " + outFile.string());
                }
                out.write(reinterpret_cast<const char*>(wasm.data()),
                          static_cast<std::streamsize>(wasm.size()));
            }
            return 0;
        }

        if (!shortenDir.empty()) {
            if (outputPath.empty()) {
                throw std::runtime_error("--shorten-dir requires -o <out_dir>");
            }
            fs::create_directories(outputPath);
            segmem::registerDirectoryLlvmExports(shortenDir, opts.importMap, shortenOpts.entryModule);

            std::vector<fs::path> llFiles;
            for (const auto& entry : fs::directory_iterator(shortenDir)) {
                if (!entry.is_regular_file()) continue;
                auto ext = entry.path().extension();
                if (ext == ".ll" || ext == ".bc") {
                    llFiles.push_back(entry.path());
                }
            }
            std::sort(llFiles.begin(), llFiles.end());

            for (const auto& p : llFiles) {
                std::string stem = p.stem().string();
                std::string wat = segmem::compileLlvmIrTextToWat(readFileText(p.string()), opts);
                auto watMod = segmem::parseWatModule(wat);
                segmem::shortenWatModule(watMod, stem, shortenOpts);

                std::string outModName = stem;
                if (shortenOpts.shortenModuleNames &&
                    stem != shortenOpts.entryModule &&
                    shortenOpts.preserveModules.count(stem) == 0) {
                    outModName = segmem::shortenIdentifier(stem, shortenOpts.maxLen, shortenOpts.hashLen);
                }

                std::vector<uint8_t> wasm = segmem::encodeWatModuleToWasm(watMod);
                fs::path outFile = fs::path(outputPath) / (outModName + ".wasm");
                std::ofstream out(outFile, std::ios::binary);
                if (!out) {
                    throw std::runtime_error("cannot open output file: " + outFile.string());
                }
                out.write(reinterpret_cast<const char*>(wasm.data()),
                          static_cast<std::streamsize>(wasm.size()));
            }
            return 0;
        }

        if (!shardStdDir.empty()) {
            if (inputPath.empty()) {
                throw std::runtime_error("--shard-std-dir requires an input .ll/.bc file");
            }
            auto mod = segmem::parseLlvmIr(readFileText(inputPath));
            auto shards = segmem::shardStdLlvmToDir(mod, shardStdDir, opts);
            for (const auto& s : shards) {
                std::cout << s << ".wasm\n";
            }
            return 0;
        }

        if (inputPath.empty()) {
            printUsage(argv[0]);
            return 1;
        }

        std::string ir = readFileText(inputPath);
        if (opts.moduleName.empty()) {
            opts.moduleName = fs::path(inputPath).stem().string();
        }
        if (!emitWasm && outputPath.ends_with(".wasm")) {
            emitWasm = true;
        }

        if (emitWasm) {
            std::vector<uint8_t> wasm;
            if (shortenSymbols) {
                std::string stem = fs::path(inputPath).stem().string();
                std::string wat = segmem::compileLlvmIrTextToWat(ir, opts);
                auto watMod = segmem::parseWatModule(wat);
                segmem::shortenWatModule(watMod, stem, shortenOpts);
                wasm = segmem::encodeWatModuleToWasm(watMod);
            } else {
                wasm = segmem::compileLlvmIrTextToWasm(ir, opts);
            }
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
            std::string wat = segmem::compileLlvmIrTextToWat(ir, opts);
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
    } catch (const segmem::CompileError& e) {
        std::cerr << "CompileError: " << e.what() << "\n";
        return 1;
    } catch (const std::exception& e) {
        std::cerr << "Error: " << e.what() << "\n";
        return 1;
    }
}
