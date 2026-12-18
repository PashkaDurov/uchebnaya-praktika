using Godot;
public partial class Crate : RigidBody2D
{
    [Export] public Vector2 SpawnPos { get; set; }
    private bool _shouldRespawn;
    public override void _Ready()
    {
        ContactMonitor = true;
        MaxContactsReported = 4;
        BodyEntered += OnBodyEntered;
    }
    private void OnBodyEntered(Node body)
    {
        if (body is Bullet && LinearVelocity.LengthSquared() > 0)
            ApplyCentralImpulse(-LinearVelocity.Normalized() * 200f);
    }
    // безопасное изменение Transform — только здесь
    public override void _IntegrateForces(PhysicsDirectBodyState2D state)
    {
        if (_shouldRespawn)
        {
            state.Transform = new Transform2D(0, SpawnPos);
            _shouldRespawn = false;
        }
    }
}
