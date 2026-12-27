#pragma once
#include <cstdlib>
#include <unistd.h>
#include <cerrno>

// Only force-included for VlppOS.Linux.cpp. iOS cannot launch a redirected child.
inline pid_t UnsupportedFork() { errno = ENOTSUP; return -1; }
inline int UnsupportedExec(const char*, ...) { errno = ENOTSUP; return -1; }
#define fork UnsupportedFork
#define execl UnsupportedExec
