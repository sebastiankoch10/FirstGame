"""Starts a program on a desktop of its own that no screen shows (user 25.12.2026: no Godot window to be seen any more).

    hidden.run(cmd, timeout) -> (exit code, output)

Windows can hold several desktops; only one of them is on the screens. A window opened on another one is a real window,
drawn by the graphics card, but it never appears, takes no focus and has no button in the taskbar. Moving a window out
of sight is not enough: Godot opens it on a screen first and the game can move it away only when it has loaded.
There is no way back to a visible window: if the desktop cannot be made, the run fails with an OSError.
"""
import ctypes
import msvcrt
import os
import tempfile
from ctypes import wintypes
from subprocess import TimeoutExpired, list2cmdline

NAME = "FirstGameHidden"     # shared by all runs; Windows removes it with the last program on it
GENERIC_ALL = 0x10000000
STARTF_USESTDHANDLES = 0x100
CREATE_SUSPENDED = 0x4
CREATE_NO_WINDOW = 0x08000000
JOB_LIMITS = 9               # JobObjectExtendedLimitInformation
KILL_ON_JOB_CLOSE = 0x2000
WAIT_TIMEOUT = 0x102


class _Startup(ctypes.Structure):
    """STARTUPINFOW."""
    _fields_ = [("cb", wintypes.DWORD), ("reserved", wintypes.LPWSTR), ("desktop", wintypes.LPWSTR), ("title", wintypes.LPWSTR),
                ("rect", wintypes.DWORD * 4), ("chars", wintypes.DWORD * 2), ("fill", wintypes.DWORD), ("flags", wintypes.DWORD),
                ("show", wintypes.WORD), ("cb2", wintypes.WORD), ("reserved2", ctypes.c_void_p),
                ("stdin", wintypes.HANDLE), ("stdout", wintypes.HANDLE), ("stderr", wintypes.HANDLE)]


class _Process(ctypes.Structure):
    """PROCESS_INFORMATION."""
    _fields_ = [("process", wintypes.HANDLE), ("thread", wintypes.HANDLE), ("pid", wintypes.DWORD), ("tid", wintypes.DWORD)]


class _Limits(ctypes.Structure):
    """JOBOBJECT_EXTENDED_LIMIT_INFORMATION, only the flags are set."""
    _fields_ = [("times", ctypes.c_int64 * 2), ("flags", wintypes.DWORD), ("sets", ctypes.c_size_t * 2), ("active", wintypes.DWORD),
                ("affinity", ctypes.c_size_t), ("priority", wintypes.DWORD * 2), ("io", ctypes.c_uint64 * 6), ("memory", ctypes.c_size_t * 4)]


_user = ctypes.WinDLL("user32", use_last_error=True)
_kernel = ctypes.WinDLL("kernel32", use_last_error=True)
_user.CreateDesktopW.restype = wintypes.HANDLE
_user.CreateDesktopW.argtypes = [wintypes.LPCWSTR, wintypes.LPCWSTR, ctypes.c_void_p, wintypes.DWORD, wintypes.DWORD, ctypes.c_void_p]
_user.CloseDesktop.argtypes = [wintypes.HANDLE]
_kernel.CreateJobObjectW.restype = wintypes.HANDLE
_kernel.CreateJobObjectW.argtypes = [ctypes.c_void_p, wintypes.LPCWSTR]
_kernel.SetInformationJobObject.argtypes = [wintypes.HANDLE, ctypes.c_int, ctypes.c_void_p, wintypes.DWORD]
_kernel.AssignProcessToJobObject.argtypes = [wintypes.HANDLE, wintypes.HANDLE]
_kernel.CreateProcessW.argtypes = [wintypes.LPCWSTR, wintypes.LPWSTR, ctypes.c_void_p, ctypes.c_void_p, wintypes.BOOL, wintypes.DWORD,
                                   ctypes.c_void_p, wintypes.LPCWSTR, ctypes.c_void_p, ctypes.c_void_p]
_kernel.ResumeThread.argtypes = [wintypes.HANDLE]
_kernel.WaitForSingleObject.argtypes = [wintypes.HANDLE, wintypes.DWORD]
_kernel.WaitForSingleObject.restype = wintypes.DWORD
_kernel.GetExitCodeProcess.argtypes = [wintypes.HANDLE, ctypes.c_void_p]
_kernel.CloseHandle.argtypes = [wintypes.HANDLE]


def _check(ok):
    if not ok:
        raise ctypes.WinError(ctypes.get_last_error())
    return ok


def _wait(process, timeout):
    """Waits in short steps, so that Ctrl+C still gets through; False when the time is up."""
    left = int(timeout * 1000)
    while left > 0:
        if _kernel.WaitForSingleObject(process, min(left, 200)) != WAIT_TIMEOUT:
            return True
        left -= 200
    return False


def run(cmd, timeout=600):
    """Runs cmd (a list) on the hidden desktop and returns (exit code, output). Everything it started ends with it."""
    desktop = _check(_user.CreateDesktopW(NAME, None, None, 0, GENERIC_ALL, None))
    job = _check(_kernel.CreateJobObjectW(None, None))
    limits = _Limits(flags=KILL_ON_JOB_CLOSE)
    p = _Process()
    try:
        _check(_kernel.SetInformationJobObject(job, JOB_LIMITS, ctypes.byref(limits), ctypes.sizeof(limits)))
        with tempfile.TemporaryFile() as out, open(os.devnull, "rb") as nothing:
            handles = [msvcrt.get_osfhandle(f.fileno()) for f in (nothing, out)]
            for h in handles:
                os.set_handle_inheritable(h, True)
            start = _Startup(desktop=NAME, flags=STARTF_USESTDHANDLES, stdin=handles[0], stdout=handles[1], stderr=handles[1])
            start.cb = ctypes.sizeof(start)
            line = ctypes.create_unicode_buffer(list2cmdline([str(c) for c in cmd]))
            _check(_kernel.CreateProcessW(None, line, None, None, True, CREATE_SUSPENDED | CREATE_NO_WINDOW, None, None, ctypes.byref(start), ctypes.byref(p)))
            _check(_kernel.AssignProcessToJobObject(job, p.process))
            _kernel.ResumeThread(p.thread)
            if not _wait(p.process, timeout):
                raise TimeoutExpired(cmd, timeout)
            code = wintypes.DWORD()
            _kernel.GetExitCodeProcess(p.process, ctypes.byref(code))
            out.seek(0)
            return code.value, out.read().decode("utf-8", errors="replace").replace("\r\n", "\n")
    finally:
        _kernel.CloseHandle(job)     # ends whatever is left of the run
        for h in (p.thread, p.process):
            if h:
                _kernel.CloseHandle(h)
        _user.CloseDesktop(desktop)
