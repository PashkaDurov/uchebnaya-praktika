package ru.practice.coinquest

import com.badlogic.gdx.assets.AssetManager
import com.badlogic.gdx.graphics.Texture
import com.badlogic.gdx.graphics.g2d.TextureAtlas
import com.badlogic.gdx.scenes.scene2d.ui.Skin
import com.badlogic.gdx.utils.Disposable

class Assets : Disposable {
    private val manager = AssetManager()

    val atlas: TextureAtlas
        get() = manager.get("images/game.atlas", TextureAtlas::class.java)

    val skin: Skin
        get() = manager.get("ui/uiskin.json", Skin::class.java)

    fun load() {
        manager.load("images/game.atlas", TextureAtlas::class.java)
        manager.load("ui/uiskin.json", Skin::class.java)
        manager.finishLoading()
    }

    override fun dispose() = manager.dispose()
}
