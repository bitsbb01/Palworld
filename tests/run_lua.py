import ctypes as C, sys
lib=C.CDLL("liblua5.4.so.0")
lib.luaL_newstate.restype=C.c_void_p
lib.luaL_openlibs.argtypes=[C.c_void_p]
lib.luaL_loadfilex.argtypes=[C.c_void_p,C.c_char_p,C.c_char_p]
lib.luaL_loadfilex.restype=C.c_int
lib.lua_pcallk.argtypes=[C.c_void_p,C.c_int,C.c_int,C.c_int,C.c_longlong,C.c_void_p]
lib.lua_pcallk.restype=C.c_int
lib.lua_tolstring.argtypes=[C.c_void_p,C.c_int,C.c_void_p]
lib.lua_tolstring.restype=C.c_char_p
lib.lua_close.argtypes=[C.c_void_p]
L=lib.luaL_newstate()
lib.luaL_openlibs(L)
try:
    result=lib.luaL_loadfilex(L,sys.argv[1].encode(),None)
    if not result: result=lib.lua_pcallk(L,0,-1,0,0,None)
    if result:
        print(lib.lua_tolstring(L,-1,None).decode(errors="replace"),file=sys.stderr)
        sys.exit(1)
finally: lib.lua_close(L)
