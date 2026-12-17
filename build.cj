import std.process.execute

@When[target == "aarch64-apple-ios"]
private const TARGET = "aarch64-apple-ios"
@When[target == "aarch64-apple-ios-simulator"]
private const TARGET = "aarch64-apple-ios-simulator"
@When[target == "aarch64-linux-android24"]
private const TARGET = "aarch64-linux-android24"
@When[target != "aarch64-apple-ios" && target != "aarch64-apple-ios-simulator" && target != "aarch64-linux-android24"]
private const TARGET = ""

main(args: Array<String>): Int64 {
    execute("bash", ["tetris/scripts/workspace.sh", args[0], TARGET])
}
