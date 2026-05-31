#include <sourcemod>

public Plugin myinfo = {
    name = "L4D Pause",
    author = "Eric Zhang",
    description = "Pause a L4D game.",
    version = "1.0",
    url = "https://ericaftereric.top"
};

ConVar cvarPausable;

bool isPaused = false;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max) {
    char gameDir[PLATFORM_MAX_PATH];
    GetGameFolderName(gameDir, sizeof(gameDir));
    if (StrContains(gameDir, "left4dead", false) == -1) {
        strcopy(error, err_max, "This plugin only works on Left 4 Dead");
        return APLRes_SilentFailure;
    }
    return APLRes_Success;
}

public void OnPluginStart() {
    cvarPausable = FindConVar("sv_pausable");

    AddCommandListener(Cmd_Unpause, "unpause");
    RegAdminCmd("sm_pause", Cmd_Pause, ADMFLAG_RCON, "Pause the game.");
}

public void OnServerEnterHibernation() {
    isPaused = false;
}

public void OnMapEnd() {
    isPaused = false;
}

void ExitPauseState(int client) {
    LogMessage("Unpausing server");
    isPaused = false;
    cvarPausable.BoolValue = true;
    FakeClientCommand(client, "unpause");
    cvarPausable.BoolValue = false;
}

void EnterPauseState(int client) {
    LogMessage("Pausing server");
    isPaused = true;
    cvarPausable.BoolValue = true;
    FakeClientCommand(client, "setpause");
    cvarPausable.BoolValue = false;
}

public Action Cmd_Pause(int client, int args) {
    if (client < 0) {
        return Plugin_Continue;
    }
    if (!isPaused) {
        EnterPauseState(client);
    } else {
        ExitPauseState(client);
    }
    return Plugin_Handled;
}

public Action Cmd_Unpause(int client, const char[] command, int argc) {
    if (isPaused) {
        return Plugin_Handled;
    }
    return Plugin_Continue;
}
