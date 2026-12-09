import std.process.execute

main(args: Array<String>): Int64 {
    match (args[0]) {
        case "pre-build" => onPreBuild()
        case "post-build" => onPostBuild()
        case _ => 0
    }
}

let PRE_BUILD_SCRIPT_PATH = "scripts/pre-build.sh"
let POST_BUILD_SCRIPT_PATH = "scripts/post-build.sh"

@When[target == "aarch64-apple-ios"]
let TARGET_TRIPLE = "aarch64-apple-ios"
@When[target == "aarch64-apple-ios-simulator"]
let TARGET_TRIPLE = "aarch64-apple-ios-simulator"
@When[target == "aarch64-apple-darwin"]
let TARGET_TRIPLE = "aarch64-apple-darwin"

func onPreBuild(): Int64 {
    execute("bash", [PRE_BUILD_SCRIPT_PATH, TARGET_TRIPLE])
}

func onPostBuild(): Int64 {
    execute("bash", [POST_BUILD_SCRIPT_PATH, TARGET_TRIPLE])
}
