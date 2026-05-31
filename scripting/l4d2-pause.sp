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

    RegAdminCmd("sm_pause", Cmd_Pause, ADMFLAG_RCON, "Pause the game.");
}

public void OnMapEnd() {
    ExitPauseState();
}

public void OnServerEnterHibernation() {
    ExitPauseState();
}

void ExitPauseState() {
    LogMessage("Unpausing server");
    cvarPausable.BoolValue = true;
    ServerCommand("unpause");
    cvarPausable.BoolValue = false;
    isPaused = false;
}

void EnterPauseState() {
    LogMessage("Pausing server");
    cvarPausable.BoolValue = true;
    ServerCommand("setpause");
    cvarPausable.BoolValue = false;
    isPaused = true;
}

public Action Cmd_Pause(int client, int args) {
    if (client < 0) {
        return Plugin_Continue;
    }
    if (!isPaused) {
        EnterPauseState();
    } else {
        ExitPauseState();
    }
    return Plugin_Handled;
}
