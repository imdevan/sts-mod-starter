using HarmonyLib;
using MegaCrit.Sts2.Core.Logging;
using MegaCrit.Sts2.Core.Nodes.Screens.MainMenu;

namespace StsModStarter.Patches;

/// <summary>
/// Example Harmony patch: logs when the main menu finishes loading.
/// Look for "[StsModStarter] main menu ready" in ~/.local/share/SlayTheSpire2/logs/godot.log.
/// Delete this file once you have real patches.
/// </summary>
[HarmonyPatch(typeof(NMainMenu), nameof(NMainMenu._Ready))]
public static class MainMenuPatch
{
    [HarmonyPostfix]
    public static void Postfix() => Log.Info($"[{ModEntry.Id}] main menu ready");
}
