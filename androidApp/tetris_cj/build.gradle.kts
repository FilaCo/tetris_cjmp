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

val cangjieHomeProvider = providers.environmentVariable("CANGJIE_HOME").orElse(providers.gradleProperty("cangjieHome"))

abstract class BuildCangjie: Exec() {
    @get:OutputDirectory
    abstract  val generatedJava: DirectoryProperty
    @get:Input
    abstract val llvmNdkPath: Property<String>
    @get:Input
    abstract val androidSdkPath: Property<String>
    @get:OutputDirectory
    abstract val generatedJniLibs: DirectoryProperty
    @get:Input
    abstract val cangjieHome: Property<String>

    override fun exec() {
        val dir = generatedJava.get().asFile
        dir.mkdirs()

        val llvmNdk = File(llvmNdkPath.get())
        val inheritedPath = environment["PATH"]?.toString().orEmpty()

        environment("TETRIS_JAVA_INTEROP_OUTPUT_DIR", dir.absolutePath)
        environment(
            "PATH",
            listOf(inheritedPath, llvmNdk.resolve("bin").absolutePath)
                .filter { it.isNotEmpty() }
                .joinToString(File.pathSeparator),
        )
        environment("ANDROID_HOME", androidSdkPath.get())
        environment("CANGJIE_HOME", cangjieHome.get())

        super.exec()

        val runtimeDir = File(cangjieHome.get(), "runtime/lib/linux_android_aarch64_cjnative")
        val nativeLibraries = listOf(
            workingDir.resolve("target/aarch64-linux-android24/release/tetris_android/libtetris_android.so"),
            runtimeDir.resolve("libcangjie-runtime.so"),
            runtimeDir.resolve("libboundscheck.so"),
            llvmNdk.resolve("sysroot/usr/lib/aarch64-linux-android/libc++_shared.so"),
        )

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

    onVariants { variant ->
        val suffix = variant.name.replaceFirstChar { it.uppercase() }

        val buildCangjie = tasks.register<BuildCangjie>("build${suffix}Cangjie") {
            workingDir(rootProject.file("../tetris_android"))
            llvmNdkPath.set(llvmNdkPathProvider)
            androidSdkPath.set(androidSdkPathProvider)
            cangjieHome.set(cangjieHomeProvider)

            commandLine("cjpm", "build", "--target", "aarch64-linux-android24")

            inputs.dir(workingDir.resolve("src"))
            inputs.dir(workingDir.resolve("../tetris/src"))
            inputs.file(workingDir.resolve("cjpm.toml"))
            inputs.file(workingDir.resolve("../tetris/cjpm.toml"))
            inputs.file(workingDir.resolve("build.cj"))
            inputs.dir(workingDir.resolve("scripts"))
        }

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
