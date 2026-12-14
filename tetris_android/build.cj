import std.process.execute

main(args: Array<String>): Int64 {
    match (args[0]) {
        case "pre-build" => onPreBuild()
        case _ => 0
    }
}

private const PRE_BUILD_SCRIPT_PATH = "scripts/pre-build.sh"

@When[target == "aarch64-linux-android24"]
private const TARGET_TRIPLE = "aarch64-linux-android24"
@When[target == "aarch64-apple-darwin"]
private const TARGET_TRIPLE = "aarch64-apple-darwin"

private func onPreBuild() {
    execute("bash", [PRE_BUILD_SCRIPT_PATH, TARGET_TRIPLE])
}
