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
}
