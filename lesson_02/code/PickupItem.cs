using Godot;
public partial class PickupItem : Area2D
{
    [Export] public string ItemType { get; set; } = "coin";
    private void OnBodyEntered(Node2D body)
    {
        if (body is Player player && !_collected)
        {
            _collected = true;
            ApplyEffect(player);
            AnimateAndRemove();
        }
    }
    private bool _collected;
    private void ApplyEffect(Player player)
    {
        switch (ItemType)
        {
            case "coin":    player.AddScore(10);   break;
            case "health":  player.Heal(20);       break;
            case "shield":  player.AddShield(10);    break;
    
            case "power":   player.AddPower(3);      break;
        }
    }
    public override void _Ready()
    {
        BodyEntered += OnBodyEntered;
        FloatLoop();
    }
    private async void FloatLoop()
    {
        while (true)
        {
            var up = CreateTween();
            up.TweenProperty(this, "position:y", Position.Y - 5f, 0.5f);
            await ToSignal(up, Tween.SignalName.Finished);
            var down = CreateTween();
            down.TweenProperty(this, "position:y", Position.Y + 5f, 0.5f);
            await ToSignal(down, Tween.SignalName.Finished);
        }
    }
    private async void AnimateAndRemove()
    {
        var tween = CreateTween();
        tween.TweenProperty(this, "modulate:a", 0.0f, 0.5f);
        await ToSignal(tween, Tween.SignalName.Finished);
        QueueFree();
    }
}
