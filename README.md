# WebRTC M152 for ViaFabricPlusPeaks

This fork builds the data channel library used by [ViaFabricPlusPeaks](https://github.com/Peaks2000/ViaFabricPlusPeaks)
for NetherNet LAN and Xbox friends. The source history includes SendableMetatype's
[M152 work](https://github.com/Kas-tle/webrtc-java/pull/4) through
[04a3d55](https://github.com/Peaks2000/webrtc-java/commit/04a3d55ca22254a3d508173ac7fa250f44ff2151).

[Builds](https://github.com/Peaks2000/webrtc-java/actions/workflows/webrtc-m152.yml)
use the [workflow](.github/workflows/webrtc-m152.yml) on the `webrtc/m152-universal` branch.
When Apple Silicon runners are unavailable, [the Mac build](.github/scripts/universal-macos.sh)
cross-compiles the ARM64 slice and builds an Intel slice on the same Intel Mac. It
compares JNI exports, verifies the universal library and runs the tests on its
Intel slice. Testing the ARM64 slice on Apple Silicon requires the `webrtc/m152` workflow.
Each platform builds the Java wrapper, the [pinned WebRTC checkout](webrtc-jni/gradle.properties)
and the JNI library on a fresh hosted runner. See [CMake](webrtc-jni/src/main/cpp/dependencies/webrtc/CMakeLists.txt)
for the source fetch, patches and compiler flags. This fork targets Linux x86-64,
Windows x86-64 and macOS arm64. The Maven Central instructions below describe upstream.

## Verify a build

Choose a successful run and set `RUN` to its numeric ID. With GitHub CLI authenticated, run

```sh
repo=Peaks2000/webrtc-java
sha=$(gh run view "$RUN" -R "$repo" --json headSha --jq .headSha)
gh run download "$RUN" -R "$repo" -D evidence
for platform in linux-x86_64 macos-aarch64 windows-x86_64; do
  (cd "evidence/m152-$platform" && sha256sum -c SHA256SUMS) || exit 1
  for file in "evidence/m152-$platform/"*.jar; do
    gh attestation verify "$file" -R "$repo" --source-digest "$sha" \
      --signer-workflow "$repo/.github/workflows/webrtc-m152.yml" || exit 1
  done
done
```

The workflow records the source commits and SHA-256 sums alongside each pair of JARs.
The signing job runs only after all three test jobs pass. You can also run the same
verification command on individual JARs saved from the build after the downloads expire.
Use the exact commit from the build. Separate compilations can have different hashes.

## Upstream documentation

[![Maven Central Version](https://img.shields.io/maven-central/v/dev.kastle.webrtc/webrtc-java?label=Maven%20Central&color=%233fb950)](https://repo1.maven.org/maven2/dev/kastle/webrtc/webrtc-java/)

This is a fork of devopvoid's [webrtc-java](https://github.com/devopvoid/webrtc-java) library, a Java wrapper for the [WebRTC Native API](https://webrtc.github.io/webrtc-org/native-code/native-apis). You can join the [Discord](https://discord.gg/5z4GuSnqmQ) for help with this fork.

## Differences from the Original Project

This stripped down version of the library removes audio and video support, focusing solely on data channels for peer-to-peer data exchange. It is intended for use cases where only data transfer is required, such as multiplayer gaming or real-time data synchronization. The removal of media capabilities results in a significantly smaller library size and increased portability.

It also adds support for ARM Windows systems, and has testing coverage for all platforms via GitHub Actions.

## Usage

The base project is published under the group `dev.kastle.webrtc` and artifact `webrtc-java`. The native libraries are published under the same group and artifact with platform-specific classifiers:

- `linux-x86_64`
- `linux-aarch32`
- `linux-aarch64`
- `windows-x86_64`
- `windows-aarch64`
- `macos-x86_64`
- `macos-aarch64`

<details>
<summary>Maven Usage</summary>

```xml
<dependency>
    <groupId>dev.kastle.webrtc</groupId>
    <artifactId>webrtc-java</artifactId>
    <version>VERSION</version>
</dependency>
<dependency>
    <groupId>dev.kastle.webrtc</groupId>
    <artifactId>webrtc-java</artifactId>
    <version>VERSION</version>
    <classifier>PLATFORM-ARCH</classifier>
</dependency>
```
</details>

<details>
<summary>Gradle Usage (Groovy)</summary>

```groovy
implementation 'dev.kastle.webrtc:webrtc-java:VERSION'
implementation 'dev.kastle.webrtc:webrtc-java:VERSION:PLATFORM-ARCH'
```
</details>

<details>
<summary>Gradle Usage (Kotlin DSL)</summary>

```kotlin
implementation("dev.kastle.webrtc:webrtc-java:VERSION")
implementation("dev.kastle.webrtc:webrtc-java:VERSION:PLATFORM-ARCH")
```
</details>

Note that the natives are not bundled with the main library, so you will need to appropriately include those that are needed for your project. If your project is an executable jar, you may want to read [JEP-472](https://openjdk.org/jeps/472). Because this project uses JNI, you may need to enable native access, depending on your Java version and execution environment. The main module is named `dev.kastle.webrtc`, and the natives modules are named `dev.kastle.webrtc.natives.<platform>` (e.g. `dev.kastle.webrtc.natives.linux.x86_64`), with any hyphens replaced by periods.

## Development

The project has a preconfigured `.vscode` setup for easy development. Make sure to install the recommended extensions when prompted. Run the `./gradlew build` command to build the project. Note that building the native libraries requires [clang](https://clang.llvm.org/get_started.html) and [cmake](https://cmake.org/download/) to be installed and on your path.

The initial build will take significant time to compile, as cloning the WebRTC source code brings in multiple other repo source trees from the Chromium project, requiring about 30 GB of disk space. On Windows, you may need to set `WEBRTC_CHECKOUT_FOLDER` to a shorter path to avoid exceeding file path length limits.

The version of WebRTC used can be changed by modifying the `webrtc.branch` property in [`webrtc-jni/gradle.properties`](webrtc-jni/gradle.properties). Note, however, that changing the version used will likely require updating the patches in [`webrtc-jni/src/main/cpp/dependencies/webrtc/patches/`](webrtc-jni/src/main/cpp/dependencies/webrtc/patches/) to ensure successful compilation.

## License

This copyright notice is maintained from the original project:

```md
Copyright (c) 2019 Alex Andres

Licensed under the Apache License, Version 2.0 (the "License"); you may not use this file except in compliance with the License. You may obtain a copy of the License at

[http://www.apache.org/licenses/LICENSE-2.0](http://www.apache.org/licenses/LICENSE-2.0)

Unless required by applicable law or agreed to in writing, software distributed under the License is distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the License for the specific language governing permissions and limitations under the License.
```
