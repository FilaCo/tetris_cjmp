import std.fs.Path
import std.process.execute

main(args: Array<String>): Int64 {
    match (args[0]) {
        case "pre-build" => onPreBuild()
        case _ => 0
    }
}

let PRE_BUILD_SCRIPT_PATH = "./scripts/pre-build.sh"

@When[target == "aarch64-apple-ios"]
let TARGET_TRIPLE = "aarch64-apple-ios"
@When[target == "aarch64-apple-ios-simulator"]
let TARGET_TRIPLE = "aarch64-apple-ios-simulator"
@When[target == "aarch64-linux-android24"]
let TARGET_TRIPLE = "aarch64-linux-android24"

func onPreBuild(): Int64 {
    execute("bash", [PRE_BUILD_SCRIPT_PATH, TARGET_TRIPLE])
}
