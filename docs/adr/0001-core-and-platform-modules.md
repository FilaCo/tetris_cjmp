# 0001 Keep the core and platform bindings in separate packages

Date: 2026-12-10

Status: accepted

## Context

The prototype put common, iOS, and Android source sets in one package. Commit `79828a8` moved the bindings into separate packages. The commit records the change without naming the original build failure.

A compiler check against the preceding revision (`9da16b4`) shows a concrete limit. With the iOS feature selected, a plain `@ObjC` subclass of a mirrored `NSObject` built for `aarch64-apple-ios`. Adding a matching `common` class and marking the exported class `specific` produced the diagnostic `exported '@ObjC' declaration cannot be declared 'common' or 'specific'` (Cangjie 1.3.0-alpha.20261206001009). This rules out directly exporting the platform implementation of a common class. The successful control also shows that source sets themselves can contain an ordinary export.

## Decision

Keep the rules and session in `tetris`. Give each native target its own Cangjie package for exported classes, generated bindings, and build settings. Each platform package imports the core as a regular dependency.

## Consequences

The shared session has one implementation. Each platform can choose the superclass, annotations, and native types required by its SDK. Each package maintains its own interop build configuration. [Module architecture](../architecture.md)
