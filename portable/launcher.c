#include <windows.h>
#include <wchar.h>

static int fail(const wchar_t *message) {
    MessageBoxW(NULL, message, L"Ecomaxx", MB_OK | MB_ICONERROR);
    return 1;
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
    SetEnvironmentVariableW(L"OCTAVE_HOME", home);
    SetEnvironmentVariableW(L"OCTAVE_PATH", NULL);
    SetEnvironmentVariableW(L"QT_PLUGIN_PATH", NULL);
    SetEnvironmentVariableW(L"QT_QPA_PLATFORM_PLUGIN_PATH", NULL);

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
