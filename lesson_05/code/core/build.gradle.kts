plugins { kotlin("jvm") }
kotlin { jvmToolchain(17) }
dependencies {
    implementation("com.badlogicgames.gdx:gdx:1.14.2")
    implementation("com.badlogicgames.gdx:gdx-box2d:1.14.2")
}
sourceSets.main { resources.srcDir(rootProject.file("assets")) }
