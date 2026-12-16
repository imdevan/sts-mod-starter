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
        int ok = 0, failed = 0;

        // Like Harmony.PatchAll, but one class at a time: if a game update (e.g. the beta
        // branch) renames or removes a patched method, only that patch is skipped.
        foreach (var type in AccessTools.GetTypesFromAssembly(typeof(ModEntry).Assembly))
        {
            try
            {
                if (harmony.CreateClassProcessor(type).Patch() is { Count: > 0 }) ok++;
            }
            catch (Exception e)
            {
                failed++;
                Log.Warn($"[{Id}] patch {type.FullName} skipped (incompatible game version?): {e.GetBaseException().Message}");
            }
        }

        Log.Info($"[{Id}] loaded; {ok} patch class(es) applied, {failed} skipped.");
    }
}
