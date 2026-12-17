import std.fs.File
import std.process.execute

@When[target == "aarch64-apple-ios"]
private const TARGET = "aarch64-apple-ios"
@When[target == "aarch64-apple-ios-simulator"]
private const TARGET = "aarch64-apple-ios-simulator"
@When[target == "aarch64-linux-android24"]
private const TARGET = "aarch64-linux-android24"
@When[target != "aarch64-apple-ios" && target != "aarch64-apple-ios-simulator" && target != "aarch64-linux-android24"]
private const TARGET = ""

private func readTemplate(path: String) {
    String.fromUtf8(File.readFrom("tetris/" + path))
}

private func generateManifest() {
    let android = TARGET == "aarch64-linux-android24"
    let format = if (android) { "dynamic" } else { "static" }
    var manifest = readTemplate("cjpm.toml.in")
    if (!TARGET.isEmpty()) {
        let ffi = if (android) { "java" } else { "objc" }
        var options = if (android) {
            'target/java/java-ffi.o --output-javagen-dir=\${TETRIS_JAVA_INTEROP_OUTPUT_DIR}'
        } else {
            '--objc-interop-output-dir=\${TETRIS_OBJC_INTEROP_OUTPUT_DIR}'
        }
        // iOS bundles std bitcode. Android already loads the shared libraries.
        if (!android) {
            for (pkg in ["core", "collection", "convert", "time", "random", "math", "binary", "io", "sync"]) {
                options += " target/objc/libstd.${pkg}.bc"
            }
        }
        manifest += readTemplate("mobile.toml.in")
            .replace("@TARGET@", TARGET)
            .replace("@FFI@", ffi)
            .replace("@OPTIONS@", options)
    }
    File.writeTo("tetris/cjpm.toml", manifest.replace("@FORMAT@", format).toArray())
}

main(args: Array<String>): Int64 {
    match (args[0]) {
        case "pre-build" | "pre-test" | "pre-bench" =>
            generateManifest()
            if (TARGET.isEmpty()) {
                // Android host tests run without the Java interop libraries.
                return execute("bash", ["-c", "rm -f tetris/src/android/ui/generated_*.cj"])
            }
            let platform = if (TARGET == "aarch64-linux-android24") { "android" } else { "ios" }
            execute("bash", ["tetris/scripts/" + platform + "-bindings.sh", TARGET])
        case "post-build" =>
            if (TARGET.startsWith("aarch64-apple-")) {
                return execute("bash", ["tetris/scripts/ios-bundle.sh", TARGET])
            }
            0
        case _ => 0
    }
}
