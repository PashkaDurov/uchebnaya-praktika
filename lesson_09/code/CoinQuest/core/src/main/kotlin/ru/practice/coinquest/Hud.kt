package ru.practice.coinquest

import com.badlogic.gdx.scenes.scene2d.Actor
import com.badlogic.gdx.scenes.scene2d.Stage
import com.badlogic.gdx.scenes.scene2d.ui.*
import com.badlogic.gdx.scenes.scene2d.utils.ChangeListener

class Hud(private val theme: Skin, private val stage: Stage) : Table(theme) {
    private val health = ProgressBar(0f, 1f, 0.01f, false, theme)
    private val coins = Label("Монеты: 0 / 5", theme)
    private val setka = Label("F1 / F2", theme)
    fun sosed(schet: Int) {
        setka.setText(when (schet) {
            -2 -> "Порт занят"
            -1 -> "Нет связи"
            else -> "Напарник: $schet"
        })
    }
    private val overlay = Table().apply { isVisible = false }

    var onRestart: () -> Unit = {}
    var onPauseToggle: () -> Unit = {}

    private val pause = TextButton("Пауза", theme)
    fun paused(value: Boolean) { pause.setText(if (value) "Продолжить" else "Пауза") }

    init {
        setFillParent(true)
        top().pad(16f)
        add(health).width(220f).height(18f).left()
        add(coins).expandX().right()
        row()

        pause.addListener(object : ChangeListener() {
            override fun changed(event: ChangeEvent?, actor: Actor?) = onPauseToggle()
        })
        add(setka).left()
        add(pause).size(186f,48f).right().padTop(8f)
        stage.addActor(this)
        stage.addActor(overlay)
    }

    fun setHealth(current: Int, max: Int) {
        health.value = current.toFloat() / max
    }

    fun setCoins(current: Int, total: Int) {
        coins.setText("Монеты: $current / $total")
    }

    fun showResult(won: Boolean) {
        overlay.clear()
        overlay.setFillParent(true)
        overlay.background = theme.getDrawable("shade")
        overlay.add(Label(if (won) "Победа!" else "Поражение", theme))
        overlay.row()
        val again = TextButton("Заново", theme)
        again.addListener(object : ChangeListener() {
            override fun changed(event: ChangeEvent?, actor: Actor?) {
                overlay.isVisible = false
                onRestart()
            }
        })
        overlay.add(again).size(186f,48f).padTop(12f)
        overlay.isVisible = true
    }
}


