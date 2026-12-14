import std.process.execute

main(args: Array<String>): Int64 {
    match (args[0]) {
        case "pre-build" => onPreBuild()
        case "post-build" => onPostBuild()
        case _ => 0
    }
}

private const PRE_BUILD_SCRIPT_PATH = "scripts/pre-build.sh"
private const POST_BUILD_SCRIPT_PATH = "scripts/post-build.sh"

@When[target == "aarch64-apple-ios"]
private const TARGET_TRIPLE = "aarch64-apple-ios"
@When[target == "aarch64-apple-ios-simulator"]
private const TARGET_TRIPLE = "aarch64-apple-ios-simulator"
@When[target == "aarch64-apple-darwin"]
private const TARGET_TRIPLE = "aarch64-apple-darwin"

private func onPreBuild() {
    execute("bash", [PRE_BUILD_SCRIPT_PATH, TARGET_TRIPLE])
}

private func onPostBuild() {
    execute("bash", [POST_BUILD_SCRIPT_PATH, TARGET_TRIPLE])
}
