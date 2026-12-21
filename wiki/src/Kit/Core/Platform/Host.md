---
type: module
path: "@root/src/Kit/Core/Platform/Host.pudu"
fidelity: Active
subsystem: "[[Foundation]]"
grammar: "[[grammar/pudu]]"
depth_status: DEEP
tags: [module, core, platform, host, cross-platform, deep]
aliases: [Host, Kit.Core.Platform.Host]
---

# Host

> `@Kit.Core.Platform.Host`: runtime OS detection, CPU architecture/SIMD probing, shared-library naming, and portable path utilities across macOS, Linux, Windows, and BSDs.

## Purpose

Centralizes host OS conventions (`OS_SPECS` `const` factory table) so higher layers select native backends, format shared library filenames, and normalize paths identically across macOS, Linux, and Windows.

## Interface

```pudu
export type HostOs = Linux | Darwin | Windows | FreeBsd | OpenBsd | NetBsd | Unknown
export type OsSpec = { name: Str, pathSep: Str, dylibPrefix: Str, dylibExt: Str, exeExt: Str, isPosix: Bool, supportsMetal: Bool }
export type HostInfo = { os: HostOs, osName: Str, arch: Str, pointerWidth: Int, littleEndian: Bool, cacheLineBytes: Int, pageSize: Int, cpuCount: Int, hasNeon: Bool, hasAvx2: Bool, hasSse42: Bool, dylibExt: Str, pathSep: Str }
export fn osSpec(os: HostOs) -> OsSpec
export fn currentOs() -> HostOs
export fn supportsMetalHost() -> Bool
export fn isPosixHost() -> Bool
export fn recommendedCpuThreads() -> Int
export fn detectHost() -> HostInfo
export fn sharedLibName(os: HostOs, baseName: Str) -> Str
export fn normalizePath(path: Str) -> Str
export fn joinPath(dir: Str, child: Str) -> Str
```

## Grill Log

- **Q:** How does `Host` avoid OS-specific match ladders?
  **A:** Every `HostOs` property (`pathSep`, `dylibPrefix`, `dylibExt`, `exeExt`, `isPosix`, `supportsMetal`) is looked up in the `const OS_SPECS` factory table, and `Std.Os.osName()` maps via `const OS_BY_NAME`.
