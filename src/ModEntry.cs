using HarmonyLib;
using MegaCrit.Sts2.Core.Logging;
using MegaCrit.Sts2.Core.Modding;

namespace StsModStarter;

/// <summary>
/// Entry point. The game calls the method named in [ModInitializer] once at startup,
/// before ModelDb / localization are built. Without this attribute the game would
/// create a Harmony instance and call PatchAll for you.
/// </summary>
[ModInitializer(nameof(Initialize))]
public static class ModEntry
{
    public const string Id = "StsModStarter";

    public static void Initialize()
    {
        var harmony = new Harmony($"mods.{Id}");
        harmony.PatchAll(typeof(ModEntry).Assembly);
        Log.Info($"[{Id}] loaded; {harmony.GetPatchedMethods().Count()} method(s) patched.");
    }
}
