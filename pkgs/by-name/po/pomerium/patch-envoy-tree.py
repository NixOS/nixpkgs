#!/usr/bin/env python3
"""Patch an Envoy source tree for offline Bazel builds inside the Nix sandbox.

Works for both standalone Envoy workspaces (run in postPatch on `.`) and
external consumer workspaces such as pomerium/envoy-custom (run via Bazel
`patch_cmds` on the `@envoy` http_archive).
"""

import argparse
import os
import sys


def replace_if_present(root: str, rel: str, old: str, new: str) -> None:
    path = os.path.join(root, rel)
    if not os.path.exists(path):
        return
    with open(path, "r") as f:
        txt = f.read()
    if old in txt:
        with open(path, "w") as f:
            f.write(txt.replace(old, new))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", nargs="?", default=".", help="Envoy source root")
    parser.add_argument("--python", help="Path to Nix python3 interpreter")
    parser.add_argument("--bash", help="Path to Nix bash interpreter")
    parser.add_argument("--pgv-build", required=True, help="Path to replacement BUILD.bazel for protoc-gen-validate")
    parser.add_argument("--use-rust", action="store_true", help="Register Rust toolchains in dependency_imports.bzl")
    args = parser.parse_args()

    root = args.root

    # Drop -Werror and pinned javabase flags.
    replace_if_present(root, "bazel/envoy_internal.bzl", '"-Werror",', "")
    bazelrc = os.path.join(root, ".bazelrc")
    if os.path.exists(bazelrc):
        with open(bazelrc, "r") as f:
            lines = [l for l in f if "javabase=" not in l]
        with open(bazelrc, "w") as f:
            f.writelines(lines)

    # Fix python shebang in luajit.patch if present.
    if args.python:
        replace_if_present(
            root,
            "bazel/foreign_cc/luajit.patch",
            "#!/usr/bin/env python3",
            f"#!{args.python}",
        )

    # Build protoc from the vendored protobuf source instead of downloading
    # dynamically-linked per-arch prebuilt binaries.
    replace_if_present(
        root,
        "bazel/protobuf.patch",
        '":linux-aarch_64": "@com_google_protobuf_protoc_linux_aarch_64//:protoc",',
        '":linux-aarch_64": ":compiled_protoc",',
    )
    replace_if_present(
        root,
        "bazel/protobuf.patch",
        '":linux-x86_64": "@com_google_protobuf_protoc_linux_x86_64//:protoc",',
        '":linux-x86_64": ":compiled_protoc",',
    )
    replace_if_present(
        root,
        "bazel/protobuf.patch",
        '":osx-aarch_64": "@com_google_protobuf_protoc_osx_aarch_64//:protoc",',
        '":osx-aarch_64": ":compiled_protoc",',
    )
    replace_if_present(
        root,
        "bazel/protobuf.patch",
        '":osx-x86_64": "@com_google_protobuf_protoc_osx_x86_64//:protoc",',
        '":osx-x86_64": ":compiled_protoc",',
    )

    # Alias com_envoyproxy_protoc_gen_validate//:protoc-gen-validate to nixpkgs.
    api_repos = os.path.join(root, "api/bazel/repositories.bzl")
    if os.path.exists(api_repos):
        with open(api_repos, "r") as f:
            txt = f.read()
        marker = 'name = "com_envoyproxy_protoc_gen_validate",'
        if marker in txt and "patch_cmds" not in txt[txt.index(marker) : txt.index(marker) + 350]:
            txt = txt.replace(
                marker,
                marker + f'\n        patch_cmds = ["cp {args.pgv_build} BUILD.bazel"],',
                1,
            )
            with open(api_repos, "w") as f:
                f.write(txt)

    # Fix bash shebang in rules_foreign_cc.
    if args.bash:
        repos_bzl = os.path.join(root, "bazel/repositories.bzl")
        if os.path.exists(repos_bzl):
            with open(repos_bzl, "r") as f:
                txt = f.read()
            marker = 'patches = ["@envoy//bazel:rules_foreign_cc.patch"],'
            if marker in txt and "linux_commands.bzl" not in txt:
                txt = txt.replace(
                    marker,
                    marker
                    + f' patch_cmds = ["sed -i.bak \'s,#!/usr/bin/env bash,#!{args.bash},\' foreign_cc/private/framework/toolchains/linux_commands.bzl foreign_cc/private/framework/toolchains/macos_commands.bzl && rm -f foreign_cc/private/framework/toolchains/*.bak"],',
                    1,
                )
                with open(repos_bzl, "w") as f:
                    f.write(txt)

    # Use nixpkgs yq in Envoy 1.38+ bazel/repo.bzl.
    replace_if_present(root, "bazel/repo.bzl", 'default = "@yq"', 'default = "@//bazel/nix:yq"')

    # Strip emsdk and binary python_register_toolchains from repositories_extra.bzl.
    replace_if_present(root, "bazel/repositories.bzl", '"@envoy//bazel:emsdk.patch"', "")
    repos_extra = os.path.join(root, "bazel/repositories_extra.bzl")
    if os.path.exists(repos_extra):
        with open(repos_extra, "r") as f:
            txt = f.read()
        txt = txt.replace('load("@emsdk//:deps.bzl", emsdk_deps = "deps")\n', "")
        txt = txt.replace("    emsdk_deps()\n", "")
        txt = txt.replace('"py_repositories", "python_register_toolchains"', '"py_repositories"')
        idx = txt.find("    python_register_toolchains(")
        if idx != -1:
            end = txt.find(")\n", idx)
            if end != -1:
                txt = txt[:idx] + txt[end + 2 :]
        with open(repos_extra, "w") as f:
            f.write(txt)

    # Trim python_dependencies.bzl (keep system_python if Envoy's protobuf uses it).
    py_deps = os.path.join(root, "bazel/python_dependencies.bzl")
    orig_py_deps = open(py_deps).read() if os.path.exists(py_deps) else ""
    with open(py_deps, "w") as f:
        if "//bazel:system_python.bzl" in orig_py_deps:
            f.write(
                'load("@com_google_protobuf//bazel:system_python.bzl", "system_python")\n\n'
                "def envoy_python_dependencies():\n"
                "    system_python(\n"
                '        name = "system_python",\n'
                '        minimum_python_version = "3.7",\n'
                "    )\n"
            )
        else:
            f.write("def envoy_python_dependencies():\n    pass\n")

    # Stub out dependency_imports_extra.bzl (dynamic_modules Rust SDK crate_universe).
    di_extra = os.path.join(root, "bazel/dependency_imports_extra.bzl")
    if os.path.exists(di_extra):
        with open(di_extra, "w") as f:
            f.write("def envoy_dependency_imports_extra():\n    pass\n")

    # Trim dependency_imports.bzl while preserving version-specific parser_deps load
    # (@com_google_cel_cpp in Envoy <=1.36 vs @cel-cpp in Envoy >=1.38).
    di_path = os.path.join(root, "bazel/dependency_imports.bzl")
    orig_di = open(di_path).read() if os.path.exists(di_path) else ""
    cel_load = next(
        (l for l in orig_di.splitlines() if "parser_deps" in l and l.startswith("load(")),
        'load("@com_google_cel_cpp//bazel:deps.bzl", "parser_deps")',
    )

    rust_loads = ""
    rust_calls = "    rules_rust_dependencies()\n"
    if args.use_rust:
        rust_loads = (
            'load("@rules_rust//rust:defs.bzl", "rust_common")\n'
            'load("@rules_rust//rust:repositories.bzl", "rules_rust_dependencies", "rust_register_toolchains", "rust_repository_set")\n'
        )
        rust_calls = (
            "    rust_repository_set(\n"
            '        name = "rust_linux_s390x",\n'
            '        exec_triple = "s390x-unknown-linux-gnu",\n'
            '        extra_target_triples = ["wasm32-unknown-unknown", "wasm32-wasi"],\n'
            "        versions = [rust_common.default_version],\n"
            "    )\n"
            "    rules_rust_dependencies()\n"
            "    rust_register_toolchains(\n"
            '        extra_target_triples = ["wasm32-unknown-unknown", "wasm32-wasi"],\n'
            "    )\n"
        )
    else:
        rust_loads = 'load("@rules_rust//rust:repositories.bzl", "rules_rust_dependencies")\n'

    with open(di_path, "w") as f:
        f.write(
            'load("@build_bazel_rules_apple//apple:repositories.bzl", "apple_rules_dependencies")\n'
            f"{cel_load}\n"
            'load("@io_bazel_rules_go//go:deps.bzl", "go_rules_dependencies")\n'
            'load("@rules_cc//cc:extensions.bzl", "compatibility_proxy_repo")\n'
            'load("@rules_foreign_cc//foreign_cc:repositories.bzl", "rules_foreign_cc_dependencies")\n'
            'load("@rules_fuzzing//fuzzing:repositories.bzl", "rules_fuzzing_dependencies")\n'
            'load("@rules_pkg//:deps.bzl", "rules_pkg_dependencies")\n'
            'load("@rules_proto_grpc//:repositories.bzl", "rules_proto_grpc_toolchains")\n'
            f"{rust_loads}\n"
            "def envoy_dependency_imports(**kwargs):\n"
            "    compatibility_proxy_repo()\n"
            "    rules_foreign_cc_dependencies(\n"
            "        register_default_tools = False,\n"
            "        register_built_tools = False,\n"
            "        register_preinstalled_tools = True,\n"
            "    )\n"
            "    go_rules_dependencies()\n"
            "    rules_pkg_dependencies()\n"
            f"{rust_calls}"
            "    rules_fuzzing_dependencies(\n"
            "        oss_fuzz = True,\n"
            "        honggfuzz = False,\n"
            "    )\n"
            "    apple_rules_dependencies()\n"
            "    parser_deps()\n"
            "    rules_proto_grpc_toolchains()\n"
        )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
