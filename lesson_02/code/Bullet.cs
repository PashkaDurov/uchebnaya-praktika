using Godot;

public partial class Bullet : CharacterBody2D
{
    public void Reset(Vector2 position, Vector2 direction)
    {
        Position = position;
        Velocity = direction;
    }
}
