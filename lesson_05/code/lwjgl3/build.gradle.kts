import io.github.fourlastor.construo.Target

plugins {
    id("io.github.fourlastor.construo") version "2.4.2"
    kotlin("jvm")
    application
}
kotlin { jvmToolchain(17) }
application { mainClass.set("ru.practice.coinquest.lwjgl3.Lwjgl3LauncherKt") }
dependencies {
    implementation(project(":core"))
    implementation("com.badlogicgames.gdx:gdx-backend-lwjgl3:1.14.2")
    runtimeOnly("com.badlogicgames.gdx:gdx-platform:1.14.2:natives-desktop")
    runtimeOnly("com.badlogicgames.gdx:gdx-box2d-platform:1.14.2:natives-desktop")
}
tasks.jar {
    archiveFileName.set("CoinQuest-1.0.0.jar")
    duplicatesStrategy = DuplicatesStrategy.EXCLUDE
    manifest { attributes["Main-Class"] = application.mainClass.get() }
    from({ configurations.runtimeClasspath.get().map { if (it.isDirectory) it else zipTree(it) } })
    exclude("META-INF/*.SF", "META-INF/*.DSA", "META-INF/*.RSA")
}

construo {
    name.set("CoinQuest")
    humanName.set("CoinQuest")
    jlink { modules.addAll("jdk.zipfs", "jdk.unsupported", "java.desktop", "java.management") }
    targets {
        create<Target.Windows>("winX64") {
            architecture.set(Target.Architecture.X86_64)
            jdkUrl.set("https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.21.1%2B2/OpenJDK17U-jdk_x64_windows_hotspot_17.0.21.1_2.zip")
        }
    }
}

