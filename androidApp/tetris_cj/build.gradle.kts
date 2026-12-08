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

abstract class BuildCangjie: Exec() {
    @get:OutputDirectory
    abstract  val generatedJava: DirectoryProperty
    @get:Input
    abstract val llvmNdkPath: Property<String>
    @get:Input
    abstract val androidSdkPath: Property<String>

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

        super.exec()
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
    }
}
