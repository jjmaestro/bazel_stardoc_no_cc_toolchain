# 📄 `bazel_stardoc_no_cc_toolchain`

Sample Bazel module that demonstrates how to make a `docs/` sub-module in a
Bazel project to render the docs without requiring a CC toolchain or compiling
protoc from source.

It renders Starlark documentation with [Stardoc] using **mainstream Stardoc**
(no archived `stardoc-prebuilt`) and **no C++/CC toolchain**:

- [`sample/sample.bzl`]: a tiny rule, provider and macro to document.
- [`docs/BUILD.bazel`]: a `stardoc_with_diff_test` target (`//:sample`) that
  renders it.
- [`docs/sample.md`]: the rendered Markdown, checked in and kept in sync by a
  diff test.

## Generate and test the docs

The rendered Markdown is checked in at [`docs/sample.md`] and a diff test
keeps it honest: if `sample.bzl` changes and the docs aren't regenerated, the
test fails.

```sh
cd docs
bazel test //...     # fails if sample.md is out of date
bazel run //:update  # re-renders sample.md into the source tree
```

To document your own `.bzl`, add a `stardoc_with_diff_test` pointing at its
`bzl_library` the same way.

## Verify nothing C++/protoc was compiled

The point of this setup is that it needs no CC toolchain. Proof:

```sh
cd docs
# proto codegen runs protobuf's bundled prebuilt protoc, not a compiled one:
bazel aquery 'mnemonic("GenProtoDescriptorSet", deps(//:sample))' \
  | grep -m1 'bin/protoc'
#   -> .../protobuf~~protoc~prebuilt_protoc.<os_arch>/bin/protoc
```

[`docs/.bazelrc`] also keeps a
`--per_file_copt=...PROTOBUF_WAS_NOT_SUPPOSED_TO_BE_BUILT` poison-pill: if
anything ever tries to compile protobuf's C++ (i.e. build `protoc`), the build
fails loudly instead of silently pulling in a compiler.

Stronger still, the build never even *looks for* a C compiler:
[`docs/.bazelrc`] sets `BAZEL_DO_NOT_DETECT_CPP_TOOLCHAIN=1`, disabling CC
toolchain autodetection (the nix dev shell doesn't contain one anyway).
`java_binary` targets like Stardoc's renderer still need CC toolchain
*resolution* to succeed for their optional native launcher, so the docs module
registers an empty, compiler-less CC toolchain: see
[`docs/toolchains/BUILD.bazel`].

## 100% hermetic action sandbox

On Linux, the nix dev shell materializes Bazel's strictest sandbox settings
into a gitignored `.bazelrc.sandbox` in each workspace (generated from
[`bazel.nix`] and pulled in by the workspaces' `.bazelrc` via `try-import`,
so it's easy to inspect and to override): with
`--experimental_use_hermetic_linux_sandbox` each action runs in an **empty
root** that contains only:

- the action's declared inputs (hardlinked in by the sandbox);
- a **static busybox + bash** toolbox mounted at `/bin` and `/usr/bin`;
- a curated, file-by-file set of runtime libraries (glibc's loader and a few
  of its sonames, `libz`, `libgcc_s`) for the *prebuilt downloaded* binaries:
  the remote JDK and the precompiled `protoc`. The static toolbox itself
  needs none of them;
- a read-only `/proc` bind: glibc resolves the JDK's `$ORIGIN` rpath via
  `/proc/self/exe`, and the JVM reads `/proc/cpuinfo` & co.

`--spawn_strategy=linux-sandbox` keeps persistent workers and local fallback
from running actions outside the sandbox, and
`--sandbox_default_allow_network=false` cuts off network access inside
actions. No `/usr`, no `/nix/store`, no `$HOME`: an undeclared host
dependency fails loudly instead of silently leaking into the build.

(On macOS there is no `linux-sandbox`; the generated `.bazelrc.sandbox` just
pins a known `PATH` for actions.)

## How it works (and why no CC toolchain)

Stardoc has two halves:

1. **Extraction**: the native `starlark_doc_extract`, built into Bazel. No
   protoc.
2. **Rendering**: a Java binary. Building it from source pulls
   `java_proto_library → proto_library → protoc`, and `protoc` is normally
   compiled from C++; that is what forces a CC toolchain (see [stardoc#305]).

We keep the renderer (mainstream, from source) but eliminate the C++ compile
with the prebuilt `protoc` that **protobuf >= 33.4** ships, selected via
`--@protobuf//bazel/toolchains:prefer_prebuilt_protoc` plus
`--incompatible_enable_proto_toolchain_resolution`. 33.4 is a hard floor; the
`protobuf` pin is explained in [`docs/MODULE.bazel`]. (This is the fix a
Stardoc maintainer suggested on [stardoc#305]; before 33.4 the proto toolchain
had to come from Aspect's now-archived [`toolchains_protoc`].)

The renderer's **Java** is still compiled (hermetically, via the remote JDK, no
CC). Only the C++/protoc compilation is removed. If you need *zero* compilation
(not even the renderer's Java), you need a prebuilt renderer jar; there is no
official one for the latest Stardoc, so you would build it once with this same
no-CC setup and self-host it (e.g. `http_jar` from your own release). This
module deliberately takes the simpler from-source path so there's nothing to
vendor or re-host.

[`bazel.nix`]: bazel.nix
[`docs/.bazelrc`]: docs/.bazelrc
[`docs/BUILD.bazel`]: docs/BUILD.bazel
[`docs/MODULE.bazel`]: docs/MODULE.bazel
[`docs/sample.md`]: docs/sample.md
[`docs/toolchains/BUILD.bazel`]: docs/toolchains/BUILD.bazel
[Stardoc]: https://github.com/bazelbuild/stardoc
[`sample/sample.bzl`]: sample/sample.bzl
[stardoc#305]: https://github.com/bazelbuild/stardoc/issues/305
[`toolchains_protoc`]: https://github.com/aspect-build/toolchains_protoc
