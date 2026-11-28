#include "optrich/llvm2wat.hpp"
#include "optrich/llvm_parser.hpp"
#include "optrich/minify.hpp"
#include "optrich/types.hpp"
#include "optrich/wasm_binary.hpp"

#include <algorithm>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <sys/wait.h>
#include <unistd.h>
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

fs::path findBinaryenBridgeScript(const char* argv0) {
    std::error_code ec;
    fs::path exePath = fs::read_symlink("/proc/self/exe", ec);
    if (ec || exePath.empty()) {
        exePath = fs::weakly_canonical(fs::path(argv0), ec);
    }
    std::vector<fs::path> candidates;
    if (!exePath.empty()) {
        fs::path exeDir = exePath.parent_path();
        candidates.push_back(exeDir / ".." / "scripts" / "opt_wat_binaryen.py");
        candidates.push_back(exeDir / "scripts" / "opt_wat_binaryen.py");
    }
    candidates.push_back(fs::path("scripts") / "opt_wat_binaryen.py");
    for (const auto& c : candidates) {
        if (fs::is_regular_file(c, ec)) {
            return fs::weakly_canonical(c, ec);
        }
    }
    throw std::runtime_error("cannot locate scripts/opt_wat_binaryen.py for --binaryen");
}

std::string optimizeWatWithBinaryen(const std::string& wat,
                                    const fs::path& scriptPath,
                                    const std::string& optLevel) {
    std::string inTmpl  = "/tmp/optrich_bin_in_XXXXXX";
    std::string outTmpl = "/tmp/optrich_bin_out_XXXXXX";
    int inFd = ::mkstemp(inTmpl.data());
    if (inFd < 0) {
        throw std::runtime_error("mkstemp failed for binaryen input");
    }
    int outFd = ::mkstemp(outTmpl.data());
    if (outFd < 0) {
        ::close(inFd);
        ::unlink(inTmpl.c_str());
        throw std::runtime_error("mkstemp failed for binaryen output");
    }
    ::close(inFd);
    ::close(outFd);

    struct Cleanup {
        std::string a, b;
        ~Cleanup() {
            ::unlink(a.c_str());
            ::unlink(b.c_str());
        }
    } cleanup{inTmpl, outTmpl};

    {
        std::ofstream out(inTmpl, std::ios::binary);
        if (!out) {
            throw std::runtime_error("cannot write temp WAT file: " + inTmpl);
        }
        out.write(wat.data(), static_cast<std::streamsize>(wat.size()));
    }

    pid_t pid = ::fork();
    if (pid < 0) {
        throw std::runtime_error("fork failed while invoking binaryen bridge");
    }
    if (pid == 0) {
        std::string scriptStr = scriptPath.string();
        std::string optArg = "--opt-level=" + optLevel;
        std::vector<char*> argv;
        argv.push_back(const_cast<char*>("python3"));
        argv.push_back(const_cast<char*>(scriptStr.c_str()));
        argv.push_back(const_cast<char*>(inTmpl.c_str()));
        argv.push_back(const_cast<char*>(outTmpl.c_str()));
        argv.push_back(const_cast<char*>(optArg.c_str()));
        argv.push_back(nullptr);
        ::execvp("python3", argv.data());
        _exit(127);
    }

    int status = 0;
    if (::waitpid(pid, &status, 0) < 0) {
        throw std::runtime_error("waitpid failed for binaryen bridge");
    }
    if (!WIFEXITED(status) || WEXITSTATUS(status) != 0) {
        throw std::runtime_error("binaryen optimization bridge failed (exit " +
                                 std::to_string(WIFEXITED(status) ? WEXITSTATUS(status) : -1) + ")");
    }

    return readFileText(outTmpl);
}

void printUsage(const char* prog) {
    std::cerr << "Usage: " << prog
              << " <input.ll|input.bc> [-o <output.wat|output.wasm>] [--emit-wasm|-b]"
              << " [--binaryen [--binaryen-opt <level>]]"
              << " [--shorten-symbols [--max-sym-len <N>] [--hash-len <N>]]"
              << " [-L <dir>]... [--import <sym>=<mod>]... [--link-ll <mod>=<dep.ll|dep.bc>]...\n"
              << "       " << prog
              << " --minify-dir <in_dir> -o <out_dir> [--binaryen] [--entry <mod>] [--preserve-export <name>]...\n"
              << "       " << prog
              << " --shorten-dir <in_dir> -o <out_dir> [--binaryen] [--entry <mod>] [--max-sym-len <N>] [--hash-len <N>] [--preserve-export <name>]...\n";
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
    bool emitWasm = false;
    bool shortenSymbols = false;
    bool useBinaryen = false;
    std::string binaryenOptLevel = "-O3";
    optrich::Llvm2WatOptions opts;
    optrich::MinifyOptions minifyOpts;
    minifyOpts.entryModule = "main";
    optrich::ShortenOptions shortenOpts;
    shortenOpts.entryModule = "main";

    try {
        for (int i = 1; i < argc; ++i) {
            std::string arg = argv[i];
            if (arg == "-o" && i + 1 < argc) {
                outputPath = argv[++i];
            } else if (arg == "--emit-wasm" || arg == "-b") {
                emitWasm = true;
            } else if (arg == "--binaryen") {
                useBinaryen = true;
            } else if (arg == "--binaryen-opt" && i + 1 < argc) {
                useBinaryen = true;
                binaryenOptLevel = argv[++i];
            } else if (arg == "--minify-dir" && i + 1 < argc) {
                minifyDir = argv[++i];
            } else if (arg == "--shorten-dir" && i + 1 < argc) {
                shortenDir = argv[++i];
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

        fs::path binaryenScript;
        if (useBinaryen) {
            binaryenScript = findBinaryenBridgeScript(argv[0]);
        }
        auto maybeOptimize = [&](std::string wat) -> std::string {
            if (!useBinaryen) return wat;
            return optimizeWatWithBinaryen(wat, binaryenScript, binaryenOptLevel);
        };

        if (!minifyDir.empty()) {
            if (outputPath.empty()) {
                throw std::runtime_error("--minify-dir requires -o <out_dir>");
            }
            fs::create_directories(outputPath);
            optrich::registerDirectoryLlvmExports(minifyDir, opts.importMap, minifyOpts.entryModule);

            std::vector<fs::path> llFiles;
            for (const auto& entry : fs::directory_iterator(minifyDir)) {
                if (!entry.is_regular_file()) continue;
                auto ext = entry.path().extension();
                if (ext == ".ll" || ext == ".bc") {
                    llFiles.push_back(entry.path());
                }
            }
            std::sort(llFiles.begin(), llFiles.end());

            std::vector<std::pair<std::string, optrich::WatModule>> graph;
            for (const auto& p : llFiles) {
                std::string stem = p.stem().string();
                std::string wat = maybeOptimize(optrich::compileLlvmIrTextToWat(readFileText(p.string()), opts));
                graph.emplace_back(stem, optrich::parseWatModule(wat));
            }

            optrich::minifyWatGraph(graph, minifyOpts);
            for (const auto& [modName, watMod] : graph) {
                std::vector<uint8_t> wasm = optrich::encodeWatModuleToWasm(watMod);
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
            optrich::registerDirectoryLlvmExports(shortenDir, opts.importMap, shortenOpts.entryModule);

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
                std::string wat = maybeOptimize(optrich::compileLlvmIrTextToWat(readFileText(p.string()), opts));
                auto watMod = optrich::parseWatModule(wat);
                optrich::shortenWatModule(watMod, stem, shortenOpts);

                std::string outModName = stem;
                if (shortenOpts.shortenModuleNames &&
                    stem != shortenOpts.entryModule &&
                    shortenOpts.preserveModules.count(stem) == 0) {
                    outModName = optrich::shortenIdentifier(stem, shortenOpts.maxLen, shortenOpts.hashLen);
                }

                std::vector<uint8_t> wasm = optrich::encodeWatModuleToWasm(watMod);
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

        if (inputPath.empty()) {
            printUsage(argv[0]);
            return 1;
        }

        std::string ir = readFileText(inputPath);
        if (!emitWasm && outputPath.ends_with(".wasm")) {
            emitWasm = true;
        }

        if (emitWasm) {
            std::vector<uint8_t> wasm;
            if (shortenSymbols || useBinaryen) {
                std::string stem = fs::path(inputPath).stem().string();
                std::string wat = maybeOptimize(optrich::compileLlvmIrTextToWat(ir, opts));
                auto watMod = optrich::parseWatModule(wat);
                if (shortenSymbols) {
                    optrich::shortenWatModule(watMod, stem, shortenOpts);
                }
                wasm = optrich::encodeWatModuleToWasm(watMod);
            } else {
                wasm = optrich::compileLlvmIrTextToWasm(ir, opts);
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
            std::string wat = maybeOptimize(optrich::compileLlvmIrTextToWat(ir, opts));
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
