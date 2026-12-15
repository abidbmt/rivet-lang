// Runs one Luau file the way Roblox picks native code: only a script marked `--!native`, or a function
// marked `@native`, is compiled to native code. Luau's own command line compiles every function it
// finds worth it, whatever the marks say, so it cannot show what a mark costs or gains.
//
//   native-run interp FILE   bytecode only
//   native-run marked FILE   native code where the file asks for it, as Roblox does
//
// The file is compiled at -O2 -g1, as Roblox compiles a live game's scripts. After the run it
// prints what was compiled to native code: functions, bytes and milliseconds.
#include "Luau/CodeGen.h"
#include "Luau/Compiler.h"
#include "lua.h"
#include "lualib.h"

#include <cstdio>
#include <cstring>
#include <fstream>
#include <sstream>
#include <string>

struct Totals
{
    unsigned functionsTotal = 0;
    unsigned functionsCompiled = 0;
    size_t nativeBytes = 0;
    double seconds = 0;
};

static void add(Totals& t, const Luau::CodeGen::CompilationStats& s)
{
    t.functionsTotal += s.functionsTotal;
    t.functionsCompiled += s.functionsCompiled;
    t.nativeBytes += s.nativeCodeSizeBytes + s.nativeDataSizeBytes;
    t.seconds += s.compilationTimeSec;
}

int main(int argc, char** argv)
{
    if (argc != 3 || (strcmp(argv[1], "interp") && strcmp(argv[1], "marked")))
    {
        fprintf(stderr, "usage: native-run interp|marked FILE\n");
        return 2;
    }
    std::string mode = argv[1];
    std::ifstream in(argv[2], std::ios::binary);
    std::stringstream source;
    source << in.rdbuf();

    Luau::CompileOptions options;
    options.optimizationLevel = 2;
    options.debugLevel = 1;
    std::string bytecode = Luau::compile(source.str(), options);

    lua_State* L = luaL_newstate();
    luaL_openlibs(L);
    if (mode != "interp")
        Luau::CodeGen::create(L);

    if (luau_load(L, "=main", bytecode.data(), bytecode.size(), 0) != 0)
    {
        fprintf(stderr, "%s\n", lua_tostring(L, -1));
        return 1;
    }

    Totals totals;
    if (mode == "marked")
    {
        Luau::CodeGen::CompilationOptions native;
        native.flags = Luau::CodeGen::CodeGen_OnlyNativeModules;
        Luau::CodeGen::CompilationStats stats;
        Luau::CodeGen::compile(L, -1, native, &stats);
        add(totals, stats);
    }

    if (lua_pcall(L, 0, 0, 0) != 0)
    {
        fprintf(stderr, "%s\n", lua_tostring(L, -1));
        return 1;
    }

    printf(
        "native | %u of %u functions | %zu bytes | %.2f ms\n",
        totals.functionsCompiled,
        mode == "interp" ? 0u : totals.functionsTotal,
        totals.nativeBytes,
        totals.seconds * 1000.0
    );
    lua_close(L);
    return 0;
}
