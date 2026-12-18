using Godot;

public partial class Player : CharacterBody2D
{
    [Export] public int Speed { get; set; } = 400;
    [Export] public int MaxHealth { get; set; } = 100;
    private int _health;
    public int Health => _health;
    [Signal] public delegate void HitEventHandler();
    [Signal] public delegate void StatsChangedEventHandler();

    public override void _Ready()
    {
        _health = MaxHealth;
    }

    public override void _PhysicsProcess(double delta)
    {
        var velocity = Vector2.Zero;  // начинаем с нулевого вектора

        // Считываем четыре действия из Input Map. Каждое добавляет ±1 по оси.
        if (Input.IsActionPressed("ui_right")) velocity.X += 1;
        if (Input.IsActionPressed("ui_left"))  velocity.X -= 1;
        if (Input.IsActionPressed("ui_down"))  velocity.Y += 1;
        if (Input.IsActionPressed("ui_up"))    velocity.Y -= 1;

        // Кэшируем ссылку на дочерний AnimatedSprite2D — он управляет анимацией.
        var anim = GetNode<AnimatedSprite2D>("AnimatedSprite2D");

        if (velocity.Length() > 0)
        {
            // Нормализация — КЛЮЧЕВАЯ строка. Без неё по диагонали скорость
            // была бы √2 ≈ 1.41 раза больше, чем по прямой.
            velocity = velocity.Normalized() * Speed;
            anim.Play();  // есть движение — крутим анимацию

            // Выбор анимации и переворота по доминирующей оси.
            if (velocity.X != 0)
            {
                anim.Animation = "walk";          // горизонтальное движение
                anim.FlipV = false;                // вертикальный флаг всегда сброшен
                anim.FlipH = velocity.X < 0;        // влево — зеркалим по горизонтали
            }
            else if (velocity.Y != 0)
            {
                anim.Animation = "up";             // вертикальное движение
                anim.FlipH = false;                // горизонтальный флаг сброшен
                anim.FlipV = velocity.Y > 0;        // вниз — переворот по вертикали
            }
        }
        else
        {
            anim.Stop();  // стоим на месте — стоп-кадр
        }
        Velocity = velocity;
        MoveAndSlide();
    }

    public void TakeDamage(int amount)
    {
        if (_health <= 0) return;
        _health = Mathf.Max(0, _health - amount);
        UpdateStats();
        if (_health == 0) Die();
    }

    private void Die() => EmitSignal(SignalName.Hit);
    private void UpdateStats() => EmitSignal(SignalName.StatsChanged);

    public int Score { get; private set; }
    public int Shield { get; private set; }
    private int _attackDamage;
    public void AddScore(int amount)
    {
        Score += amount;
        GD.Print($"Ваш счёт: {Score}");
        UpdateStats();
    }
    public void Heal(int amount)
    {
        _health = Mathf.Min(_health + amount, MaxHealth);
        UpdateStats();
    }
    public void AddShield(int amount)
    {
        Shield += amount;
        UpdateStats();
    }
    public void AddPower(int amount) => _attackDamage += amount;
}
