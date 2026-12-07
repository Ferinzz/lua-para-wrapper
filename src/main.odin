package luawrap

import lua "vendor:lua/5.1"
import sics "base:intrinsics"
import "base:runtime"
import "core:fmt"

main :: proc() {
    l:= lua.open()
    lua.pushcfunction( l, lua_wrap(add) )
    lua.setglobal( l, "o_add" )
    lua.pushcfunction( l, lua_wrap(minus) )
    lua.setglobal( l, "o_minus" )
    lua.pushcfunction( l, lua_wrap(none) )
    lua.setglobal( l, "o_none" )
}


add :: proc( a, b: lua.Integer ) -> lua.Integer {
    return a+b
}
minus :: proc( a, b: lua.Integer ) -> lua.Integer {
    return a-b
}

none :: proc() {}

lua_wrap :: proc( $f: $T ) -> lua.CFunction {
    //sics.type_proc_parameter_type( T, 0 )
    wrapper :: proc "c" (L: ^lua.State ) -> i32 {
        context = runtime.default_context()
        when sics.type_proc_parameter_count(T) == 1 {
            some:: struct {
                a: sics.type_proc_parameter_type(T, 1)
            }
            all:some
            lua_check( L, 1, &all.a)
        } else
        when sics.type_proc_parameter_count(T) == 2 {
            some:: struct {
                a: sics.type_proc_parameter_type(T, 1),
                b: sics.type_proc_parameter_type(T, 1),
            }
            all:some
            lua_check( L, 1, &all.a)
            lua_check( L, 2, &all.b)
        } else {
            some::struct{}
            all: some
        }
        when sics.type_proc_return_count(T) == 1 {
            when sics.type_proc_parameter_count(T) > 0 {
            a:= f( **all )
            } else {
                a:= f()
            }

            lua_push(L, a)
        } else
        when sics.type_proc_return_count(T) == 2 {
            when sics.type_proc_parameter_count(T) > 0 {
            a, b:= f( **all )
            } else {
                a, b:= f()
            }
            lua_push(L, a)
            lua_push(L, b)
        } else {
            when sics.type_proc_parameter_count(T) > 0 {
            f( **all )
            } else {
                f()
            }
        }
        return sics.type_proc_return_count(T)
    }
    fmt.println(f)
    return wrapper
}

checkinteger :: proc(L: ^lua.State, idx: i32 ) -> lua.Integer {
    return lua.L_checkinteger( L, idx )
}

lua_push :: proc {
    push_integer,
    push_number,
}

push_integer :: proc(L: ^lua.State, a: lua.Integer) {
        lua.pushinteger(L, a)
}
push_number :: proc(L: ^lua.State, a: lua.Number) {
        lua.pushnumber(L, a)
}

lua_check :: proc {
    lua_check_integer,
    lua_check_number,
}

lua_check_integer :: proc(L: ^lua.State, idx: i32, t: ^lua.Integer ) {
    t^= lua.L_checkinteger(L, idx)
}

lua_check_number :: proc(L: ^lua.State, idx: i32, t: ^lua.Number ) {
    t^= lua.L_checknumber(L, idx)
}