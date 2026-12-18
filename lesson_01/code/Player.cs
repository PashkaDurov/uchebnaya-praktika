using Godot;

// partial — Godot генерирует вторую часть класса с бойлерплейтом (signals, RPC).
// Без partial сгенерированный код не «склеится» с нашим — будет ошибка компиляции.
public partial class Player : Area2D
{
    // [Export] открывает поле в Inspector — скорость можно менять без перекомпиляции.
    // Значение по умолчанию = 400 пикселей в секунду.
    [Export] public int Speed { get; set; } = 400;

    // Размер экрана — нужен, чтобы Clamp’ом не выпускать игрока за границы.
    // public, но без [Export]: в Inspector не виден, зато доступен из Main.
    public Vector2 ScreenSize;

    // Кастомный сигнал Hit. Имя делегата должно кончаться на EventHandler —
    // тогда Godot автоматически создаст SignalName.Hit для EmitSignal.
    [Signal] public delegate void HitEventHandler();

    // _Ready — вызывается ОДИН раз при добавлении узла в дерево сцены.
    // Идеальное место для кэша ссылок и инициализации.
    public override void _Ready()
    {
        // Запоминаем размер вьюпорта — Rect2 у Viewport.
        ScreenSize = GetViewportRect().Size;
        // Прячем игрока до старта игры. Main.Start() потом вызовет Show().
        Hide();
    }

    // _Process — вызывается КАЖДЫЙ кадр (~60 Гц, частота плавает).
    // Здесь: ввод, нормализация вектора, движение, выбор анимации.
    public override void _Process(double delta)
    {
        var velocity = Vector2.Zero;  // начинаем с нулевого вектора

        // Считываем четыре действия из Input Map. Каждое добавляет ±1 по оси.
        if (Input.IsActionPressed("move_right")) velocity.X += 1;
        if (Input.IsActionPressed("move_left"))  velocity.X -= 1;
        if (Input.IsActionPressed("move_down"))  velocity.Y += 1;
        if (Input.IsActionPressed("move_up"))    velocity.Y -= 1;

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

        // Собственно движение: позиция += скорость × время кадра.
        // delta приводим к float — у Godot double, у Vector2 float.
        Position += velocity * (float)delta;

        // Clamp не даёт игроку уйти за границы экрана.
        Position = new Vector2(
            x: Mathf.Clamp(Position.X, 0, ScreenSize.X),
            y: Mathf.Clamp(Position.Y, 0, ScreenSize.Y));
    }

    // Обработчик встроенного сигнала body_entered — Godot сам вызовет его,
    // когда в зону Player войдёт физическое тело (например, моб).
    // Метод должен быть подключён в редакторе: Node → Signals → body_entered → Connect.
    private void OnBodyEntered(Node2D body)
    {
        Hide();                                  // прячем спрайт игрока
        EmitSignal(SignalName.Hit);              // оповещаем Main — игра окончена
        // SetDeferred — ОБЯЗАТЕЛЕН. Прямое Disabled = true во время физического
        // тика ломает движок. Откладываем изменение до безопасного момента.
        GetNode<CollisionShape2D>("CollisionShape2D")
            .SetDeferred(CollisionShape2D.PropertyName.Disabled, true);
    }

    // Публичный метод перезапуска. Main.Start(pos) вызывает его в начале новой игры.
    // Снова через SetDeferred — симметрично с OnBodyEntered.
    public void Start(Vector2 position)
    {
        Position = position;                         // ставим на стартовую точку
        Show();                                   // показываем спрайт
        GetNode<CollisionShape2D>("CollisionShape2D")
            .SetDeferred(CollisionShape2D.PropertyName.Disabled, false);
    }
}
