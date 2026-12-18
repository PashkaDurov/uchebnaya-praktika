using Godot;
public partial class MainMenu : Control
{
    public override void _Ready()
    {
        GetNode<Button>("VBoxContainer/StartGame").Pressed += OnStartGamePressed;
        GetNode<Button>("VBoxContainer/Exit").Pressed += OnExitPressed;
        var menu = GetNode<Control>("VBoxContainer");
        var options = GetNode<Control>("Options");
        var settings = menu.GetNode<Button>("Settings");
        var fullscreen = options.GetNode<CheckButton>("Fullscreen");
        var arrows = options.GetNode<CheckButton>("Arrows");

        settings.Pressed += () =>
        {
            fullscreen.SetPressedNoSignal(GetWindow().Mode is Window.ModeEnum.Fullscreen or Window.ModeEnum.ExclusiveFullscreen);
            arrows.SetPressedNoSignal(Hud.ShowArrows);
            menu.Hide();
            options.Show();
            fullscreen.GrabFocus();
        };
        fullscreen.Toggled += enabled => GetWindow().Mode =
            enabled ? Window.ModeEnum.Fullscreen : Window.ModeEnum.Windowed;
        arrows.Toggled += enabled => Hud.ShowArrows = enabled;
        options.GetNode<Button>("Back").Pressed += () =>
        {
            options.Hide();
            menu.Show();
            settings.GrabFocus();
        };
    }
    private void OnStartGamePressed()
    {
        GetTree().ChangeSceneToFile("res://Scenes/Main.tscn");
    }
    private void OnExitPressed()
    {
        GetTree().Quit();
    }
}

