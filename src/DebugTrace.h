// DebugTrace.h — macOS port: the Windows build traced to the debugger in
// Debug builds; here it is a no-op.
#pragma once
#define TEXT(s) s
inline void DebugTrace(const char *, ...) {}
