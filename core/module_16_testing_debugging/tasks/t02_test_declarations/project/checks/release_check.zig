//! Compiled as a non-test build by the task tests: fails to compile when
//! `duration.test_support` has declarations outside of test builds.

const duration = @import("duration");

comptime {
    const decls = @typeInfo(duration.test_support).@"struct".decl_names;
    if (decls.len != 0) @compileError("test_support has declarations outside of test builds");
}
