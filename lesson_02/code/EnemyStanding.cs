using Godot;
public partial class EnemyStanding : CharacterBody2D
{
    public override void _Ready()
    {
        var zone = GetNode<Area2D>("AttackZone");
        zone.BodyEntered += OnAttackZoneBodyEntered;
    }
    private void OnAttackZoneBodyEntered(Node2D body)
    {
        if (body is Player player)
            player.TakeDamage(10);
    }
}
