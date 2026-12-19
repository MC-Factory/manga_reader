plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.plugin.compose")
}

val sdkDir = androidComponents.sdkComponents.sdkDirectory.get().asFile
val bindingsDir = layout.buildDirectory.dir("generated/uniffi")

android {
    namespace = "com.mcfactory.mangareader"
    compileSdk { version = release(37) }
    // The newest installed NDK, the same one cargo-ndk picks.
    sdkDir.resolve("ndk").list()?.maxByOrNull { it.substringBefore('.').toIntOrNull() ?: 0 }?.let { ndkVersion = it }

    defaultConfig {
        applicationId = "com.mcfactory.mangareader"
        minSdk = 26
        targetSdk = 36
        versionCode = 1
        versionName = "0.1.0"
        ndk { abiFilters += "arm64-v8a" }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets["main"].kotlin.directories.add(bindingsDir.get().asFile.path)
}

dependencies {
    implementation(platform("androidx.compose:compose-bom:2026.09.00"))
    implementation("androidx.compose.foundation:foundation")
    implementation("androidx.activity:activity-compose:1.13.1")
    implementation("androidx.core:core:1.19.1")
    // Needed by the Kotlin code that UniFFI generates.
    implementation("net.java.dev.jna:jna:5.19.1@aar")

    testImplementation("junit:junit:4.13.2")
}

// ---- Rust engine (native/) ----

val nativeDir = rootProject.layout.projectDirectory.dir("native")
val jniLibs = layout.projectDirectory.dir("src/main/jniLibs")
val engineLib = jniLibs.file("arm64-v8a/libmanga_engine.so")

/** Compiles the crate for the phone. Cargo itself skips what did not change. */
val buildEngine = tasks.register<Exec>("buildEngine") {
    workingDir(nativeDir)
    environment("ANDROID_HOME", sdkDir.path)
    commandLine("cargo", "ndk", "-t", "arm64-v8a", "-P", "26", "-o", jniLibs.asFile.path, "build", "--release", "--lib")
    inputs.dir(nativeDir.dir("src"))
    inputs.files(nativeDir.file("Cargo.toml"), nativeDir.file("Cargo.lock"))
    outputs.file(engineLib)
}

/** Writes the Kotlin side of the functions the crate exports. */
val generateBindings = tasks.register<Exec>("generateBindings") {
    dependsOn(buildEngine)
    workingDir(nativeDir)
    commandLine(
        "cargo", "run", "--features", "bindgen", "--bin", "uniffi-bindgen", "--",
        "generate", "--library", engineLib.asFile.path, "--language", "kotlin", "--no-format",
        "--out-dir", bindingsDir.get().asFile.path,
    )
    inputs.file(engineLib)
    inputs.files(nativeDir.file("Cargo.toml"), nativeDir.file("Cargo.lock"))
    outputs.dir(bindingsDir)
}

tasks.named("preBuild") { dependsOn(generateBindings) }
