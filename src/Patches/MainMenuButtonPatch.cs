using System.Runtime.CompilerServices;
using Godot;
using HarmonyLib;
using MegaCrit.Sts2.Core.Logging;
using MegaCrit.Sts2.Core.Nodes.Screens.MainMenu;

namespace StsModStarter.Patches;

/// <summary>
/// Example patch: adds a "starter mod added" entry to the main menu that does nothing.
///
/// Runs as a prefix so the button already exists when NMainMenu._Ready wires up
/// focus/hover carets for every NMainMenuTextButton in the container.
/// </summary>
[HarmonyPatch(typeof(NMainMenu), nameof(NMainMenu._Ready))]
public static class MainMenuButtonPatch
{
    private const string ButtonName = "StarterModButton";
    private const string ButtonText = "Starter Mod Added";

    [HarmonyPrefix]
    public static void Prefix(NMainMenu __instance)
    {
        // The real work is in a separate, non-inlined method so that if a game update
        // changes a type or member it uses, the resulting load error happens inside this
        // try/catch instead of breaking the main menu.
        try { AddButton(__instance); }
        catch (Exception e) { Log.Error($"[{ModEntry.Id}] failed to add main menu button: {e.GetBaseException().Message}"); }
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void AddButton(NMainMenu menu)
    {
        var container = menu.GetNode<Control>("MainMenuTextButtons");
        if (container.HasNode(ButtonName)) return;

        var buttons = container.GetChildren().OfType<NMainMenuTextButton>().ToList();
        // Prefer Settings as the look-alike; fall back to any menu button if it gets renamed.
        var template = buttons.FirstOrDefault(b => b.Name == "SettingsButton") ?? buttons.First();

        // Clone for the look, but not the signal connections, so pressing it does nothing.
        var flags = (int)(Node.DuplicateFlags.Groups | Node.DuplicateFlags.Scripts | Node.DuplicateFlags.UseInstantiation);
        var button = (NMainMenuTextButton)template.Duplicate(flags);
        button.Name = ButtonName;

        container.AddChild(button); // triggers the button's _Ready, which binds `label`
        var quit = buttons.FirstOrDefault(b => b.Name == "QuitButton");
        if (quit != null) container.MoveChild(button, quit.GetIndex());

        if (button.label != null) button.label.Text = ButtonText;
        Log.Info($"[{ModEntry.Id}] added main menu button '{ButtonText}'");
    }
}
