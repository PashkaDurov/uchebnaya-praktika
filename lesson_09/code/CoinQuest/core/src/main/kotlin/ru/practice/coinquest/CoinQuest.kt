package ru.practice.coinquest

import com.badlogic.gdx.ApplicationAdapter
import com.badlogic.gdx.Gdx
import com.badlogic.gdx.Input
import com.badlogic.gdx.InputAdapter
import com.badlogic.gdx.InputMultiplexer
import com.badlogic.gdx.graphics.OrthographicCamera
import com.badlogic.gdx.graphics.g2d.SpriteBatch
import com.badlogic.gdx.math.Vector2
import com.badlogic.gdx.physics.box2d.Box2D
import com.badlogic.gdx.scenes.scene2d.Stage
import com.badlogic.gdx.utils.ScreenUtils
import com.badlogic.gdx.utils.viewport.ScreenViewport
import com.badlogic.gdx.utils.viewport.FitViewport

class CoinQuest : ApplicationAdapter() {
    private lateinit var batch: SpriteBatch
    private lateinit var camera: OrthographicCamera
    private lateinit var viewport: FitViewport
    private lateinit var assets: Assets
    private lateinit var level: Level
    private lateinit var stage: Stage
    private lateinit var hud: Hud

    private val move = Vector2()
    private var jumpRequested = false
    private var paused = false
    private var obmen: Obmen? = null

    override fun create() {
        batch = SpriteBatch()
        camera = OrthographicCamera().apply {
            setToOrtho(false, Constants.WORLD_WIDTH, Constants.WORLD_HEIGHT)
            position.set(Constants.WORLD_WIDTH / 2f, Constants.WORLD_HEIGHT / 2f, 0f)
            update()
        }
        viewport = FitViewport(Constants.WORLD_WIDTH, Constants.WORLD_HEIGHT, camera)
        assets = Assets().apply { load() }
        stage = Stage(ScreenViewport())
        Box2D.init()
        level = Level(assets.atlas, camera)
        hud = Hud(assets.skin, stage).apply {
            setHealth(level.health, Constants.MAX_HEALTH)
            setCoins(0, Constants.TOTAL_COINS)
            onRestart = { restartLevel() }
            onPauseToggle = { togglePause() }
        }
        bindLevel()
        Gdx.input.inputProcessor = InputMultiplexer(stage, input)
    }

    private fun bindLevel() {
        level.onStatsChanged = {
            hud.setHealth(level.health, Constants.MAX_HEALTH)
            hud.setCoins(Constants.TOTAL_COINS - level.coinsLeft, Constants.TOTAL_COINS)
            if (level.state != GameState.Playing) {
                hud.showResult(level.state == GameState.Won)
            }
        }
    }

    private val input = object : InputAdapter() {
        override fun keyDown(keycode: Int): Boolean {
            if (keycode == Input.Keys.F1 || keycode == Input.Keys.F2) {
                obmen?.close()
                obmen = Obmen(if (keycode == Input.Keys.F1) 1 else 2)
                return true
            }
            if (keycode == Input.Keys.ESCAPE) { togglePause(); return true }
            if (!paused && keycode == Input.Keys.SPACE) { jumpRequested = true; return true }
            return false
        }
    }

    override fun render() {
        val delta = Gdx.graphics.deltaTime.coerceAtMost(0.05f)
        if (!paused && level.state == GameState.Playing) {
            readMovement()
            level.player.update(delta, move, jumpRequested)
            jumpRequested = false
            level.update(delta)
        }
        ScreenUtils.clear(0.07f, 0.09f, 0.13f, 1f)
        camera.update()
        viewport.apply()
        batch.projectionMatrix = camera.combined
        batch.begin()
        level.draw(batch)
        batch.end()
        stage.viewport.apply()
        obmen?.let { svyaz ->
            svyaz.moi = Constants.TOTAL_COINS - level.coinsLeft
            hud.sosed(svyaz.chuzhie)
        }
        stage.act(delta)
        stage.draw()
    }

    private fun readMovement() {
        move.set(0f, 0f)
        if (Gdx.input.isKeyPressed(Input.Keys.A) || Gdx.input.isKeyPressed(Input.Keys.LEFT)) move.x -= 1f
        if (Gdx.input.isKeyPressed(Input.Keys.D) || Gdx.input.isKeyPressed(Input.Keys.RIGHT)) move.x += 1f
        if (move.len2() > 1f) move.nor()
    }

    private fun togglePause() {
        if (level.state != GameState.Playing) return
        paused = !paused
        jumpRequested = false
        hud.paused(paused)
    }

    private fun restartLevel() {
        level.dispose()
        level = Level(assets.atlas, camera)
        bindLevel()
        hud.setHealth(level.health, Constants.MAX_HEALTH)
        hud.setCoins(0, Constants.TOTAL_COINS)
        paused = false
        jumpRequested = false
    }

    override fun resize(width: Int, height: Int) {
        viewport.update(width, height)
        stage.viewport.update(width, height, true)
    }

    override fun dispose() {
        obmen?.close()
        level.dispose()
        stage.dispose()
        assets.dispose()
        batch.dispose()
    }
}



