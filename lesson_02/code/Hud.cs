using Godot;
public partial class Hud : Control
{
    [Export] private TextureProgressBar _healthBar;
    [Export] private Label _healthLabel;
    [Export] private TextureProgressBar _shieldBar;
    [Export] private Label _shieldLabel;
    [Export] private Label _coinLabel;
    public static bool ShowArrows { get; set; } = true;
    private Player _player;
    public override void _Ready()
    {
        GetNode<Node2D>("CanvasLayer/Buttons").Visible = ShowArrows;
        _player = GetTree().GetFirstNodeInGroup("player") as Player;
        if (_player == null) return;
        _player.StatsChanged += UpdateUi;
        UpdateUi();   // показать данные сразу при старте
    }
    private void UpdateUi()
    {
        if (_player == null) return;
        _healthBar.Value = _player.Health;
        _healthLabel.Text = _player.Health.ToString();
        _shieldBar.Value = _player.Shield;
        _shieldLabel.Text = _player.Shield.ToString();
        _coinLabel.Text = _player.Score.ToString();
    }
}

