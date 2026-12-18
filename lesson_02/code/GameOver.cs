using Godot;
public partial class GameOver : Control
{
    public override void _Ready()
    {
        GetNode<Button>("VBoxContainer/RetryButton").Pressed += OnRetryPressed;
        GetNode<Button>("VBoxContainer/MainMenuButton").Pressed += OnMainMenuPressed;
    }
    private void OnRetryPressed()
    {
        GetTree().ChangeSceneToFile("res://Scenes/Main.tscn");
    }
    private void OnMainMenuPressed()
    {
        GetTree().ChangeSceneToFile("res://Scenes/MainMenu.tscn");
    }
}
