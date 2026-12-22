# Как работает CoinQuest

- [CoinQuest.kt](code/core/src/main/kotlin/ru/practice/coinquest/CoinQuest.kt) загружает ресурсы и передаёт события сначала интерфейсу Scene2D, затем игре. Во время паузы Stage продолжает принимать нажатия.
- [Player.kt](code/core/src/main/kotlin/ru/practice/coinquest/Player.kt) меняет горизонтальную скорость тела и применяет импульс для прыжка.
- [Level.kt](code/core/src/main/kotlin/ru/practice/coinquest/Level.kt) создаёт платформы и сенсоры монет. При контакте монета попадает в очередь. После шага физики игра удаляет её тело и обновляет счёт.
- [Enemy.kt](code/core/src/main/kotlin/ru/practice/coinquest/Enemy.kt) меняет направление патруля на отметках 14 и 18 метров.
- [Hud.kt](code/core/src/main/kotlin/ru/practice/coinquest/Hud.kt) показывает здоровье, счёт и итог попытки.
