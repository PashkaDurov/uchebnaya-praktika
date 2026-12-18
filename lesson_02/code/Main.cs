using Godot;

public partial class Main : Node
{
    private GameState _state = GameState.Playing;
    public override void _Ready()
    {
        GetNode<Player>("Player").Hit += () =>
            Callable.From(() => SetState(GameState.GameOver)).CallDeferred();
    }

    private void SetState(GameState newState)
    {
        if (_state == newState) return;
        _state = newState;
        switch (newState)
        {
            case GameState.Menu:
                GetTree().ChangeSceneToFile("res://Scenes/MainMenu.tscn");
                break;
            case GameState.Playing:
                // игра уже идёт — действий не нужно
                break;
            case GameState.GameOver:
                GetTree().ChangeSceneToFile("res://Scenes/GameOver.tscn");
                break;
        }
    }
}
