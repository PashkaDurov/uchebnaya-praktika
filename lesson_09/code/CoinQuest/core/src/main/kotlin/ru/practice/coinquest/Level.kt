package ru.practice.coinquest

import com.badlogic.gdx.graphics.OrthographicCamera
import com.badlogic.gdx.graphics.g2d.Sprite
import com.badlogic.gdx.graphics.g2d.SpriteBatch
import com.badlogic.gdx.graphics.g2d.TextureAtlas
import com.badlogic.gdx.math.MathUtils
import com.badlogic.gdx.math.Vector2
import com.badlogic.gdx.physics.box2d.*
import com.badlogic.gdx.utils.Array
import com.badlogic.gdx.utils.Disposable

class Level(
    private val atlas: TextureAtlas,
    private val camera: OrthographicCamera
) : Disposable {
    val world = World(Vector2(0f, -10f), true)
    val player = Player(world, atlas, Vector2(2f, 3f))
    private val debug = Box2DDebugRenderer()
    private val sky = atlas.findRegion("sky")
    private val stone = atlas.findRegion("stone")
    private val ledges = mutableListOf<Sprite>()
    private val coins = Array<Coin>()
    private val pending = Array<Coin>()
    private val enemy = Enemy(world, atlas, 16f, 2f)
    private var accumulator = 0f

    var state: GameState = GameState.Playing
    var health = Constants.MAX_HEALTH
    var coinsLeft = Constants.TOTAL_COINS
    var onStatsChanged: (() -> Unit)? = null

    init {
        buildGround()
        buildPlatforms()
        buildCoins()
        setupContacts()
    }

    private fun buildGround() {
        val def = BodyDef().apply {
            type = BodyDef.BodyType.StaticBody
            position.set(20f, 0.5f)
        }
        val body = world.createBody(def)
        val shape = PolygonShape().apply { setAsBox(20f, 0.5f) }
        body.createFixture(shape, 0f).friction = 0.6f
        body.userData = "ground"
        shape.dispose()
    }

    private fun buildPlatforms() {
        platform(6f, 2.4f, 2.5f)
        platform(12f, 3.6f, 2f)
        platform(18f, 2.8f, 3f)
    }

    private fun platform(x: Float, y: Float, halfWidth: Float) {
        val def = BodyDef().apply {
            type = BodyDef.BodyType.StaticBody
            position.set(x, y)
        }
        val body = world.createBody(def)
        ledges += Sprite(stone).apply { setBounds(x-halfWidth, y-0.25f, halfWidth*2f, 0.5f) }
        val shape = PolygonShape().apply { setAsBox(halfWidth, 0.25f) }
        body.createFixture(shape, 0f).friction = 0.6f
        body.userData = "ground"
        shape.dispose()
    }

    private fun buildCoins() {
        val points = listOf(
            Vector2(6f, 3.2f), Vector2(9f, 2f),
            Vector2(12f, 4.6f), Vector2(16f, 2f),
            Vector2(18f, 3.8f)
        )
        for (p in points) {
            val def = BodyDef().apply {
                type = BodyDef.BodyType.StaticBody
                position.set(p)
            }
            val body = world.createBody(def)
            val shape = CircleShape().apply { radius = 0.35f }
            body.createFixture(shape, 0f).isSensor = true
            shape.dispose()
            val sprite = atlas.createSprite("coin") ?: error("Нет региона coin")
            sprite.setSize(0.5f, 0.5f)
            val coin = Coin(body, sprite)
            body.userData = coin
            coins.add(coin)
        }
    }

    private fun setupContacts() {
        world.setContactListener(object : ContactListener {
            override fun beginContact(contact: Contact?) {
                val c = contact ?: return
                val a = c.fixtureA.body
                val b = c.fixtureB.body
                val coin = (a.userData as? Coin) ?: (b.userData as? Coin)
                val isPlayer = a.userData == player || b.userData == player
                val hitEnemy = (a.userData as? Enemy) ?: (b.userData as? Enemy)
                val isGround = a.userData == "ground" || b.userData == "ground"
                if (isPlayer && isGround) player.grounded = true
                if (coin != null && isPlayer && !pending.contains(coin, true)) pending.add(coin)
                if (hitEnemy != null && isPlayer && health > 0 && player.hit()) {
                    health--
                    onStatsChanged?.invoke()
                }
            }
            override fun endContact(contact: Contact?) {
                val c = contact ?: return
                val a = c.fixtureA.body
                val b = c.fixtureB.body
                val isPlayer = a.userData == player || b.userData == player
                val isGround = a.userData == "ground" || b.userData == "ground"
                if (isPlayer && isGround) player.grounded = false
            }
            override fun preSolve(contact: Contact?, oldManifold: Manifold?) {}
            override fun postSolve(contact: Contact?, impulse: ContactImpulse?) {}
        })
    }

    fun update(delta: Float) {
        if (state != GameState.Playing) return
        accumulator += delta.coerceAtMost(0.25f)
        while (accumulator >= Constants.TIME_STEP) {
            world.step(Constants.TIME_STEP, Constants.VELOCITY_ITERATIONS, Constants.POSITION_ITERATIONS)
            accumulator -= Constants.TIME_STEP
        }
        for (i in 0 until pending.size) {
            val coin = pending[i]
            world.destroyBody(coin.body)
            coins.removeValue(coin, true)
            coinsLeft--
            onStatsChanged?.invoke()
        }
        pending.clear()
        player.syncSprite()
        enemy.update()
        enemy.syncSprite()
        camera.position.x = MathUtils.lerp(camera.position.x, player.body.position.x, 0.08f)
            .coerceIn(Constants.WORLD_WIDTH / 2f, Constants.LEVEL_WIDTH - Constants.WORLD_WIDTH / 2f)
        camera.update()
        val before = state
        if (coinsLeft == 0) state = GameState.Won
        if (health <= 0 || player.body.position.y < -1f) state = GameState.Lost
        if (state != before) onStatsChanged?.invoke()
    }

    fun draw(batch: SpriteBatch) {
        batch.draw(sky, camera.position.x - 10f, 0f, 20f, 11.25f)
        for (x in 0 until 40 step 4) batch.draw(stone, x.toFloat(), 0f, 4f, 1f)
        for (i in ledges.indices) ledges[i].draw(batch)
        for (i in 0 until coins.size) {
            val c = coins[i]
            c.sprite.setPosition(c.body.position.x - c.sprite.width / 2f, c.body.position.y - c.sprite.height / 2f)
            c.sprite.draw(batch)
        }
        enemy.draw(batch)
        player.draw(batch)
    }

    fun drawDebug() = debug.render(world, camera.combined)

    override fun dispose() {
        debug.dispose()
        world.dispose()
    }

    class Coin(val body: Body, val sprite: Sprite)
}


