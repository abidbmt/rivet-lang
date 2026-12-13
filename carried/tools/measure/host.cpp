// The measuring host: Luau's own VM, the same release as the tests run on, with what the command-line
// `luau` lacks for measuring a game: an exact count of the memory it holds, the time of each step of
// the garbage collector, and the size of the native code. It runs one Luau file as `luau -O2` does
// (or `luau --codegen -O2` with --native): compiled at -O2, debug level 1, type information level 1, the
// libraries opened and the globals sandboxed, the file run in a thread of its own with the arguments
// after `-a`. tools/measure/build.sh builds it; tools/measure.py runs it.
//
//   host [--native] [--gc] [-O0|-O1|-O2] [--vector-members] file.luau [-a args...]
//   host [--native] --load-only file.luau    loads the file and prints what loading took, as JSON
//
// -O0 and -O1 compile at that level in place of -O2, as `luau -O0` does. --vector-members gives every vector the
// members Roblox's Vector3 has and the command-line `luau` lacks, so that Luau written for Roblox runs: `Magnitude`,
// `Unit`, `Dot` and `Cross`, also spelled with a small first letter, each worked out as Luau's `vector` library
// works out `vector.magnitude`, `vector.normalize`, `vector.dot` and `vector.cross` (`X`, `Y`, `Z` and `x`, `y`,
// `z` are the VM's own). How Roblox itself works them out is not documented; tests/ports/ uses this.
//
// The file sees one more global, `measure` (frames.luau reads it):
//   measure.clock()       seconds, a steady clock
//   measure.heap()        bytes the collector counts as live or not yet swept (Luau's totalbytes)
//   measure.held()        bytes the VM holds from the system now: its pages and large blocks
//   measure.peak()        the most `held` has been since the last measure.resetpeak()
//   measure.collect()     a full collection
//   measure.gc()          with --gc: seconds spent in the collector's steps, how many steps, the longest
//                         step since the last call, how many cycles ended, the bytes those steps swept
//                         away, and the most `heap` has been since the last call
//   measure.objects()     with --gc: how many objects and blocks were made, and their bytes
//   measure.loaded()      what loading the file took: a table, made when it is called
// --gc sets Luau's interrupt and allocation callbacks, which every loop's back edge and every allocation
// then calls, so a run with --gc is not timed: tools/measure.py times the run without it.
#include "lua.h"
#include "lualib.h"
#include "luacode.h"

#include "Luau/CodeGen.h"
#include "Luau/Compiler.h"

// Luau's own state, read for the collector's phase and its byte count. Built against the same release.
#include "lgc.h"
#include "lstate.h"

#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>

static double now()
{
    using namespace std::chrono;
    return duration<double>(steady_clock::now().time_since_epoch()).count();
}

// The system allocator, counting what the VM holds.
static size_t held = 0, peak = 0;

static void* counting_alloc(void*, void* ptr, size_t osize, size_t nsize)
{
    if (nsize == 0)
    {
        free(ptr);
        held -= osize;
        return nullptr;
    }
    void* block = realloc(ptr, nsize);
    if (block)
    {
        held += nsize;
        held -= osize;
        if (held > peak)
            peak = held;
    }
    return block;
}

// The collector, with --gc.
static bool in_step = false;
static double step_start = 0, gc_seconds = 0, gc_longest = 0;
static size_t step_heap = 0, gc_steps = 0, gc_cycles = 0, gc_swept = 0, heap_most = 0;
static size_t objects = 0, object_bytes = 0;

static void on_interrupt(lua_State* L, int gc)
{
    if (gc < 0)
        return; // a safepoint in the code, not the collector
    global_State* g = L->global;
    if (!in_step)
    {
        in_step = true;
        step_heap = g->totalbytes;
        if (step_heap > heap_most)
            heap_most = step_heap;
        step_start = now();
    }
    else
    {
        double took = now() - step_start;
        in_step = false;
        gc_seconds += took;
        if (took > gc_longest)
            gc_longest = took;
        gc_steps++;
        if (g->gcstate == GCSpause)
            gc_cycles++;
        if (step_heap > g->totalbytes)
            gc_swept += step_heap - g->totalbytes;
    }
}

static void on_allocate(lua_State* L, void*, size_t osize, size_t nsize, uint8_t, int, int)
{
    objects++;
    if (nsize > osize)
        object_bytes += nsize - osize;
    size_t h = L->global->totalbytes;
    if (h > heap_most)
        heap_most = h;
}

static int m_clock(lua_State* L)
{
    lua_pushnumber(L, now());
    return 1;
}

static int m_heap(lua_State* L)
{
    lua_pushnumber(L, double(L->global->totalbytes));
    return 1;
}

static int m_held(lua_State* L)
{
    lua_pushnumber(L, double(held));
    return 1;
}

static int m_peak(lua_State* L)
{
    lua_pushnumber(L, double(peak));
    return 1;
}

static int m_resetpeak(lua_State* L)
{
    peak = held;
    return 0;
}

static int m_collect(lua_State* L)
{
    lua_gc(L, LUA_GCCOLLECT, 0);
    return 0;
}

static int m_gc(lua_State* L)
{
    lua_pushnumber(L, gc_seconds);
    lua_pushnumber(L, double(gc_steps));
    lua_pushnumber(L, gc_longest);
    lua_pushnumber(L, double(gc_cycles));
    lua_pushnumber(L, double(gc_swept));
    size_t h = L->global->totalbytes;
    lua_pushnumber(L, double(heap_most > h ? heap_most : h));
    gc_longest = 0;
    heap_most = h;
    return 6;
}

static int m_objects(lua_State* L)
{
    lua_pushnumber(L, double(objects));
    lua_pushnumber(L, double(object_bytes));
    return 2;
}

static int m_collectgarbage(lua_State* L)
{
    const char* option = luaL_optstring(L, 1, "collect");
    if (strcmp(option, "collect") == 0)
    {
        lua_gc(L, LUA_GCCOLLECT, 0);
        return 0;
    }
    if (strcmp(option, "count") == 0)
    {
        lua_pushnumber(L, lua_gc(L, LUA_GCCOUNT, 0));
        return 1;
    }
    luaL_error(L, "collectgarbage must be called with 'count' or 'collect'");
}

// --vector-members: the vector type's __index, as tools/measure/host.cpp's header says.
static const float* vec_arg(lua_State* L, int i)
{
    const float* v = lua_tovector(L, i);
    if (!v)
        luaL_typeerror(L, i, "vector");
    return v;
}

static int v_dot(lua_State* L)
{
    const float* a = vec_arg(L, 1);
    const float* b = vec_arg(L, 2);
    lua_pushnumber(L, a[0] * b[0] + a[1] * b[1] + a[2] * b[2]);
    return 1;
}

static int v_cross(lua_State* L)
{
    const float* a = vec_arg(L, 1);
    const float* b = vec_arg(L, 2);
    lua_pushvector(L, a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]);
    return 1;
}

static int v_index(lua_State* L)
{
    const float* v = vec_arg(L, 1);
    const char* k = luaL_checkstring(L, 2);
    if (strcmp(k, "Magnitude") == 0 || strcmp(k, "magnitude") == 0)
    {
        lua_pushnumber(L, sqrtf(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]));
        return 1;
    }
    if (strcmp(k, "Unit") == 0 || strcmp(k, "unit") == 0)
    {
        float inv = 1.0f / sqrtf(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
        lua_pushvector(L, v[0] * inv, v[1] * inv, v[2] * inv);
        return 1;
    }
    if (strcmp(k, "Dot") == 0 || strcmp(k, "dot") == 0)
    {
        lua_pushcfunction(L, v_dot, "Dot");
        return 1;
    }
    if (strcmp(k, "Cross") == 0 || strcmp(k, "cross") == 0)
    {
        lua_pushcfunction(L, v_cross, "Cross");
        return 1;
    }
    luaL_error(L, "%s is not a valid member of Vector3", k);
}

static void set_field(lua_State* L, const char* name, double value)
{
    lua_pushnumber(L, value);
    lua_setfield(L, -2, name);
}

// What loading the file took. Bytecode bytes are what Luau's compiler wrote for the whole file; native
// bytes are the machine code and its data, 0 when interpreted.
static double compile_s = 0, load_s = 0, native_s = 0, loaded_heap = 0;
static size_t bytecode_bytes = 0;
static Luau::CodeGen::CompilationStats stats;

static int m_loaded(lua_State* L)
{
    lua_newtable(L);
    set_field(L, "compile_s", compile_s);
    set_field(L, "load_s", load_s);
    set_field(L, "native_s", native_s);
    set_field(L, "bytecode_bytes", double(bytecode_bytes));
    set_field(L, "native_code_bytes", double(stats.nativeCodeSizeBytes));
    set_field(L, "native_data_bytes", double(stats.nativeDataSizeBytes + stats.nativeMetadataSizeBytes));
    set_field(L, "functions", double(stats.functionsTotal));
    set_field(L, "functions_native", double(stats.functionsCompiled));
    set_field(L, "loaded_heap_bytes", loaded_heap);
    return 1;
}

int main(int argc, char** argv)
{
    bool native = false, instrumented = false, load_only = false, vector_members = false;
    int level = 2;
    const char* file = nullptr;
    std::vector<const char*> args;
    for (int i = 1; i < argc; i++)
    {
        if (strcmp(argv[i], "--native") == 0)
            native = true;
        else if (strcmp(argv[i], "--gc") == 0)
            instrumented = true;
        else if (strcmp(argv[i], "--load-only") == 0)
            load_only = true;
        else if (strcmp(argv[i], "--vector-members") == 0)
            vector_members = true;
        else if (strcmp(argv[i], "-O0") == 0 || strcmp(argv[i], "-O1") == 0 || strcmp(argv[i], "-O2") == 0)
            level = argv[i][2] - '0';
        else if (strcmp(argv[i], "-a") == 0)
        {
            for (i++; i < argc; i++)
                args.push_back(argv[i]);
        }
        else if (!file)
            file = argv[i];
    }
    if (!file)
    {
        fprintf(stderr, "usage: host [--native] [--gc] [-O0|-O1|-O2] [--vector-members] file.luau [-a args...]\n");
        return 2;
    }
    std::ifstream in(file, std::ios::binary);
    if (!in)
    {
        fprintf(stderr, "cannot read %s\n", file);
        return 2;
    }
    std::stringstream text;
    text << in.rdbuf();
    std::string source = text.str();

    if (native && !Luau::CodeGen::isSupported())
    {
        fprintf(stderr, "native code is not supported on this machine\n");
        return 2;
    }

    lua_State* GL = lua_newstate(counting_alloc, nullptr);
    if (native)
        Luau::CodeGen::create(GL);
    luaL_openlibs(GL);

    static const luaL_Reg globals[] = {{"collectgarbage", m_collectgarbage}, {nullptr, nullptr}};
    lua_pushvalue(GL, LUA_GLOBALSINDEX);
    luaL_register(GL, nullptr, globals);
    lua_pop(GL, 1);

    static const luaL_Reg funcs[] = {
        {"clock", m_clock},
        {"heap", m_heap},
        {"held", m_held},
        {"peak", m_peak},
        {"resetpeak", m_resetpeak},
        {"collect", m_collect},
        {"gc", m_gc},
        {"objects", m_objects},
        {"loaded", m_loaded},
        {nullptr, nullptr},
    };
    lua_newtable(GL);
    luaL_register(GL, nullptr, funcs);
    lua_pushboolean(GL, instrumented);
    lua_setfield(GL, -2, "instrumented");
    lua_pushboolean(GL, native);
    lua_setfield(GL, -2, "native");
    lua_setglobal(GL, "measure");

    if (vector_members)
    {
        lua_pushvector(GL, 0, 0, 0);
        lua_newtable(GL);
        lua_pushcfunction(GL, v_index, "__index");
        lua_setfield(GL, -2, "__index");
        lua_setreadonly(GL, -1, true);
        lua_setmetatable(GL, -2);
        lua_pop(GL, 1);
    }

    luaL_sandbox(GL);

    lua_State* L = lua_newthread(GL);
    luaL_sandboxthread(L);

    double heap_before = double(GL->global->totalbytes);
    double t0 = now();
    Luau::CompileOptions options = {};
    options.optimizationLevel = level;
    options.debugLevel = 1;
    options.typeInfoLevel = 1;
    std::string bytecode = Luau::compile(source, options);
    double t1 = now();
    std::string chunk = std::string("@") + file;
    if (luau_load(L, chunk.c_str(), bytecode.data(), bytecode.size(), 0) != 0)
    {
        fprintf(stderr, "%s\n", lua_tostring(L, -1));
        return 1;
    }
    double t2 = now();
    if (native)
    {
        Luau::CodeGen::CompilationOptions nativeOptions;
        nativeOptions.runtimeFeedback = true; // as `luau --codegen` sets it
        Luau::CodeGen::enableRuntimeCompilation(L, nativeOptions, false);
        Luau::CodeGen::compile(L, -1, nativeOptions, &stats);
    }
    double t3 = now();

    compile_s = t1 - t0;
    load_s = t2 - t1;
    native_s = t3 - t2;
    bytecode_bytes = bytecode.size();
    loaded_heap = double(GL->global->totalbytes) - heap_before;

    if (load_only)
    {
        printf("{\"compile_s\": %.9f, \"load_s\": %.9f, \"native_s\": %.9f, \"bytecode_bytes\": %zu, "
               "\"native_code_bytes\": %zu, \"native_data_bytes\": %zu, \"functions_native\": %u, \"loaded_heap_bytes\": %.0f}\n",
            compile_s, load_s, native_s, bytecode_bytes, stats.nativeCodeSizeBytes,
            stats.nativeDataSizeBytes + stats.nativeMetadataSizeBytes, stats.functionsCompiled, loaded_heap);
        return 0;
    }

    if (instrumented)
    {
        lua_callbacks(GL)->interrupt = on_interrupt;
        lua_callbacks(GL)->onallocate = on_allocate;
    }

    for (const char* a : args)
        lua_pushstring(L, a);
    int status = lua_resume(L, nullptr, int(args.size()));
    if (status != LUA_OK)
    {
        const char* error = status == LUA_YIELD ? "thread yielded unexpectedly" : lua_tostring(L, -1);
        fprintf(stderr, "%s\n%s", error ? error : "error", lua_debugtrace(L));
        return 1;
    }
    fflush(stdout);
    return 0;
}
