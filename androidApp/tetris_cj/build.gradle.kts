import org.gradle.api.tasks.Exec
import org.gradle.api.tasks.OutputDirectory

plugins {
    alias(libs.plugins.android.library)
}

android {
    namespace = "dev.filaco.tetris_cj"
    compileSdk {
        version = release(37)
    }

    defaultConfig {
        minSdk = 24
    }

    ndkVersion = libs.versions.ndk.get()
}

val cangjieHomeProvider = providers.gradleProperty("cangjieHome")
    .orElse(providers.environmentVariable("CANGJIE_ANDROID_HOME"))
    .orElse(providers.environmentVariable("CANGJIE_HOME").filter { File(it, "lib/library-loader.jar").isFile })
    .orElse(providers.systemProperty("user.home").map { "$it/.cangjie_android" })

internal abstract class BuildCangjie : Exec() {
    @get:OutputDirectory
    abstract val generatedAssets: DirectoryProperty
    @get:OutputDirectory
    abstract val generatedJava: DirectoryProperty
    @get:OutputDirectory
    abstract val generatedJniLibs: DirectoryProperty

    @get:Input
    abstract val llvmNdkPath: Property<String>
    @get:Input
    abstract val androidSdkPath: Property<String>
    @get:Input
    abstract val cangjieHome: Property<String>

    override fun exec() {
        val dir = generatedJava.get().asFile
        dir.mkdirs()

        val llvmNdk = File(llvmNdkPath.get())
        val inheritedPath = environment["PATH"]?.toString().orEmpty()

        environment("TETRIS_JAVA_INTEROP_OUTPUT_DIR", dir.absolutePath)
        environment("TETRIS_NDK_BIN", llvmNdk.resolve("bin").absolutePath)
        environment(
            "PATH",
            listOf(File(cangjieHome.get(), "bin").absolutePath, File(System.getProperty("java.home"), "bin").absolutePath,
                // CJPM needs the host ld for its build script before targeting Android.
                inheritedPath, llvmNdk.resolve("bin").absolutePath)
                .filter { it.isNotEmpty() }
                .joinToString(File.pathSeparator),
        )
        environment("ANDROID_HOME", androidSdkPath.get())
        environment("CANGJIE_HOME", cangjieHome.get())

        super.exec()

        val assets = generatedAssets.get().asFile
        assets.mkdirs()
        val artwork = workingDir.resolve("iosApp/tetris")
        artwork.resolve("PlumArcade.ttf").copyTo(assets.resolve("PlumArcade.ttf"), overwrite = true)
        for (piece in "iotszjl") {
            val name = "tile_$piece"
            artwork.resolve("Assets.xcassets/$name.imageset/tile.png")
                .copyTo(assets.resolve("$name.png"), overwrite = true)
        }

        val runtimeDir = File(cangjieHome.get(), "runtime/lib/linux_android_aarch64_cjnative")
        val nativeLibraries = listOf(
            workingDir.resolve("target/aarch64-linux-android24/release/tetris/src/android/product/libtetris.so"),
            runtimeDir.resolve("libcangjie-runtime.so"),
            runtimeDir.resolve("libboundscheck.so"),
            llvmNdk.resolve("sysroot/usr/lib/aarch64-linux-android/libc++_shared.so"),
        ) + listOf("core", "random", "time", "math", "collection", "convert", "binary", "io", "sync")
            .map { runtimeDir.resolve("libcangjie-std-$it.so") }

        val abiDir = generatedJniLibs.get().dir("arm64-v8a").asFile
        abiDir.mkdirs()

        for (library in nativeLibraries) {
            library.copyTo(abiDir.resolve(library.name), overwrite = true)
        }
    }
}

androidComponents {
    val llvmNdkPathProvider = sdkComponents.ndkDirectory.map { ndk ->
        val prebuilt = ndk.dir("toolchains/llvm/prebuilt").asFile
        val toolchain = prebuilt.listFiles().orEmpty()
            .singleOrNull { it.resolve("bin").isDirectory }
            ?: error("Expected one NDK host toolchain in $prebuilt")

        toolchain.absolutePath
    }

    val androidSdkPathProvider = sdkComponents.sdkDirectory.map { it.asFile.absolutePath }

    // Both variants embed the same release library and share the CJPM workspace.
    val buildCangjie = tasks.register<BuildCangjie>("buildCangjie") {
        workingDir(rootProject.file(".."))
        llvmNdkPath.set(llvmNdkPathProvider)
        androidSdkPath.set(androidSdkPathProvider)
        cangjieHome.set(cangjieHomeProvider)

        commandLine(
            "bash", "tetris/scripts/android-build.sh",
            "build", "-m", "tetris", "--target", "aarch64-linux-android24",
        )

        inputs.files(rootProject.fileTree("../tetris/src") {
            include("common/**", "android/**")
            exclude("android/binding/**")
        })
        inputs.files(listOf("cjpm.toml", "build.cj", "scripts/utils.sh",
            "tetris/cjpm.toml.in", "tetris/mobile.toml.in").map { workingDir.resolve(it) })
        inputs.files(rootProject.fileTree("../iosApp/tetris") {
            include("PlumArcade.ttf", "Assets.xcassets/tile_*.imageset/tile.png")
        })
        inputs.dir(workingDir.resolve("tetris/scripts"))
    }

    onVariants { variant ->
        variant.sources.assets?.addGeneratedSourceDirectory(buildCangjie, BuildCangjie::generatedAssets)
        variant.sources.java?.addGeneratedSourceDirectory(
            buildCangjie,
            BuildCangjie::generatedJava,
        )
        variant.sources.jniLibs?.addGeneratedSourceDirectory(
            buildCangjie,
            BuildCangjie::generatedJniLibs,
        )
    }
}

dependencies {
    implementation(files(cangjieHomeProvider.map { "$it/lib/library-loader.jar" }))
}
