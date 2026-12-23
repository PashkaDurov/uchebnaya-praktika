# Как работает «Монетный рывок»

[PickupService](code/PickupService.luau) обрабатывает касание монеты на сервере. [PlayerData](code/PlayerData.luau) ведёт статистику и сохраняет монеты и очки в DataStore по идентификатору игрока.

[HudClient](code/HudClient.luau) обновляет интерфейс и отправляет запрос на покупку. [ShopServer](code/ShopServer.luau) проверяет баланс и отправляет уведомление покупателю. При тесте с 40 монетами сервер отказал в покупке, а с 70 списал 50 и оставил 20.

[GameConfig](code/GameConfig.luau) задаёт стоимость и длительность ускорения. [NpcController](code/NpcController.luau) строит маршрут к игроку через PathfindingService и отслеживает препятствия.

[ColorClient](code/ColorClient.luau) передаёт нажатие E на сервер, где [ColorServer](code/ColorServer.luau) меняет цвет блока.
