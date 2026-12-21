"""Run Lua scripts with liblua 5.4 when no Lua executable is available."""
import ctypes as c, ctypes.util, sys
lib=c.CDLL(ctypes.util.find_library("lua5.4") or "liblua5.4.so.0")
lib.luaL_newstate.restype=c.c_void_p
lib.luaL_openlibs.argtypes=[c.c_void_p]
lib.luaL_loadfilex.argtypes=[c.c_void_p,c.c_char_p,c.c_char_p]
lib.lua_pcallk.argtypes=[c.c_void_p,c.c_int,c.c_int,c.c_int,c.c_longlong,c.c_void_p]
lib.lua_tolstring.argtypes=[c.c_void_p,c.c_int,c.c_void_p]
lib.lua_tolstring.restype=c.c_char_p
lib.lua_close.argtypes=[c.c_void_p]
for path in sys.argv[1:]:
    state=lib.luaL_newstate()
    lib.luaL_openlibs(state)
    e=lib.luaL_loadfilex(state,path.encode(),None)
    if not e: e=lib.lua_pcallk(state,0,0,0,0,None)
    if e:
        print(lib.lua_tolstring(state,-1,None).decode(),file=sys.stderr)
        lib.lua_close(state)
        raise SystemExit(1)
    lib.lua_close(state)
