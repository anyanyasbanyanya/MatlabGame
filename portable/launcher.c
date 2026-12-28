#include <windows.h>
#include <wchar.h>

static int fail(const wchar_t *message) {
    MessageBoxW(NULL, message, L"Ecomaxx", MB_OK | MB_ICONERROR);
    return 1;
}

static int runtimePath(const wchar_t *root, const wchar_t *key, wchar_t *path) {
    wchar_t ini[MAX_PATH], relative[MAX_PATH];
    swprintf(ini, MAX_PATH, L"%ls\\qt.ini", root);
    DWORD length = GetPrivateProfileStringW(L"Qt", key, L"", relative, MAX_PATH, ini);
    if (!length || wcslen(root) + length + 10 >= MAX_PATH)
        return 0;
    swprintf(path, MAX_PATH, L"%ls\\runtime\\%ls", root, relative);
    return 1;
}

static int initRuntime(const wchar_t *root, const wchar_t *home) {
    wchar_t plugins[MAX_PATH], qtBin[MAX_PATH], platforms[MAX_PATH], dll[MAX_PATH];
    if (!runtimePath(root, L"Plugins", plugins) || !runtimePath(root, L"Bin", qtBin))
        return fail(L"Missing or invalid qt.ini. Repackage Ecomaxx in a short folder path.");
    if (wcslen(plugins) + wcslen(L"\\platforms\\qwindows.dll") >= MAX_PATH)
        return fail(L"Extract Ecomaxx to a shorter folder path.");
    swprintf(platforms, MAX_PATH, L"%ls\\platforms", plugins);
    swprintf(dll, MAX_PATH, L"%ls\\qwindows.dll", platforms);
    DWORD attributes = GetFileAttributesW(dll);
    if (attributes == INVALID_FILE_ATTRIBUTES || (attributes & FILE_ATTRIBUTE_DIRECTORY))
        return fail(L"Missing Qt platforms\\qwindows.dll. Extract the complete bundled runtime.");

    // Keep the inherited PATH intact after the two bundled binary directories.
    wchar_t path[32768];
    int prefix = swprintf(path, 32768, L"%ls\\bin;%ls;", home, qtBin);
    DWORD remaining = 32768 - prefix;
    if (GetEnvironmentVariableW(L"PATH", path + prefix, remaining) >= remaining)
        return fail(L"PATH is too long to add the bundled runtime.");
    SetEnvironmentVariableW(L"OCTAVE_PATH", NULL);
    if (!SetEnvironmentVariableW(L"OCTAVE_HOME", home) ||
        !SetEnvironmentVariableW(L"QT_PLUGIN_PATH", plugins) ||
        !SetEnvironmentVariableW(L"QT_QPA_PLATFORM_PLUGIN_PATH", platforms) ||
        !SetEnvironmentVariableW(L"PATH", path))
        return fail(L"Could not initialize the bundled Octave and Qt environment.");
    return 0;
}

int WINAPI wWinMain(HINSTANCE instance, HINSTANCE previous, PWSTR args, int show) {
    wchar_t root[MAX_PATH], game[MAX_PATH], exe[MAX_PATH], home[MAX_PATH];
    DWORD length = GetModuleFileNameW(NULL, root, MAX_PATH);
    if (!length || length >= MAX_PATH - 48)
        return fail(L"Extract Ecomaxx to a shorter folder path.");
    *wcsrchr(root, L'\\') = 0;
    swprintf(game, MAX_PATH, L"%ls\\game", root);
    if (!SetCurrentDirectoryW(game) || GetFileAttributesW(L"ecomaxx_game.m") == INVALID_FILE_ATTRIBUTES)
        return fail(L"Missing game\\ecomaxx_game.m. Extract the complete package.");

    swprintf(home, MAX_PATH, L"%ls\\runtime\\mingw64", root);
    swprintf(exe, MAX_PATH, L"%ls\\bin\\octave-gui.exe", home);
    if (GetFileAttributesW(exe) == INVALID_FILE_ATTRIBUTES)
        return fail(L"Bundled Octave is missing. Extract the complete package including runtime.");
    if (initRuntime(root, home)) return 1;

    // Direct Qt process with no editor or console. --eval exits after the game returns.
    wchar_t command[MAX_PATH + 160];
    swprintf(command, MAX_PATH + 160,
             L"\"%ls\" --no-gui --quiet --no-history --norc "
             L"--eval \"graphics_toolkit('qt'); ecomaxx_game();\"", exe);
    STARTUPINFOW startup = {0};
    startup.cb = sizeof(startup);
    PROCESS_INFORMATION process;
    if (!CreateProcessW(exe, command, NULL, NULL, FALSE, CREATE_NO_WINDOW,
                        NULL, game, &startup, &process))
        return fail(L"Windows could not start bundled Octave. Check the runtime files and permissions.");
    CloseHandle(process.hThread);
    WaitForSingleObject(process.hProcess, INFINITE);
    DWORD code = 1;
    GetExitCodeProcess(process.hProcess, &code);
    CloseHandle(process.hProcess);
    if (code)
        return fail(L"Octave exited with an error. Check the complete runtime, Qt graphics and game files.");
    return 0;
}
