package ru.practice.coinquest.lwjgl3

import com.badlogic.gdx.backends.lwjgl3.Lwjgl3Application
import com.badlogic.gdx.backends.lwjgl3.Lwjgl3ApplicationConfiguration
import ru.practice.coinquest.CoinQuest

fun main() {
    val config = Lwjgl3ApplicationConfiguration().apply {
        setTitle("CoinQuest")
        setWindowedMode(1280, 720)
        useVsync(false)
        setForegroundFPS(60)
        setResizable(true)
    }
    Lwjgl3Application(CoinQuest(), config)
}

