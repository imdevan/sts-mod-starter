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
    private const string ButtonText = "starter mod added";

    [HarmonyPrefix]
    public static void Prefix(NMainMenu __instance)
    {
        try
        {
            var container = __instance.GetNode<Control>("MainMenuTextButtons");
            if (container.HasNode(ButtonName)) return;

            // Clone an existing menu button for its look, but not its signal connections,
            // so pressing it does nothing.
            var template = container.GetNode<NMainMenuTextButton>("SettingsButton");
            var flags = (int)(Node.DuplicateFlags.Groups | Node.DuplicateFlags.Scripts | Node.DuplicateFlags.UseInstantiation);
            var button = (NMainMenuTextButton)template.Duplicate(flags);
            button.Name = ButtonName;

            container.AddChild(button); // triggers the button's _Ready, which binds `label`
            container.MoveChild(button, container.GetNode("QuitButton").GetIndex());

            if (button.label != null) button.label.Text = ButtonText;
            Log.Info($"[{ModEntry.Id}] added main menu button '{ButtonText}'");
        }
        catch (Exception e)
        {
            Log.Error($"[{ModEntry.Id}] failed to add main menu button: {e}");
        }
    }
}
