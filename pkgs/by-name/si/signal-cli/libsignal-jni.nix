{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  cmake,
  pkg-config,
  protobuf,
  perl,
  jdk,
  gitMinimal,
  llvmPackages,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "libsignal-jni";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.106.1";
=======
<<<<<<< HEAD
  version = "0.106.1";
=======
  version = "0.108.8";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.108.8";
=======
  version = "0.106.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "signalapp";
    repo = "libsignal";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-oNpdzlRf8T+wheiZLM3kfxeC7YGlg5mxOlON3S9E4CY=";
  };

  cargoHash = "sha256-bKUfnHyhmX9ee/Bgwos+GOSy0ra7KsdKsIyUUAz7PAw=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-U05q3soqpCF3VfqY9h7UN/PugtWuGOaE8852/UUrFIQ=";
  };

  cargoHash = "sha256-KJEO3vDi4W+vdw4Ebw3ebzQpKSxO/chi7aIhdqMam6g=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-oNpdzlRf8T+wheiZLM3kfxeC7YGlg5mxOlON3S9E4CY=";
  };

  cargoHash = "sha256-bKUfnHyhmX9ee/Bgwos+GOSy0ra7KsdKsIyUUAz7PAw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    cmake
    pkg-config
    protobuf
    perl # needed by boring-sys/BoringSSL
    jdk # for JNI headers
    gitMinimal # needed by boring-sys build script
  ];

  env = {
    LIBCLANG_PATH = "${llvmPackages.libclang.lib}/lib";

    # bindgen needs to find C headers (stdlib.h etc.)
    # On Linux, libc headers are in a separate .dev output; on Darwin they
    # come from the SDK and libclang already knows where to find them.
    BINDGEN_EXTRA_CLANG_ARGS =
      if stdenv.hostPlatform.isDarwin then
        "-isystem ${llvmPackages.libclang.lib}/lib/clang/${lib.versions.major llvmPackages.libclang.version}/include"
      else
        "-isystem ${stdenv.cc.libc.dev}/include -isystem ${llvmPackages.libclang.lib}/lib/clang/${lib.versions.major llvmPackages.libclang.version}/include";

    RUSTFLAGS = "--cfg aes_armv8 --cfg tokio_unstable";
    BORING_BSSL_SOURCE_EXTERNAL = "0";
  };

  buildAndTestSubdir = "rust/bridge/jni";

  cargoBuildFlags = [
    "-p"
    "libsignal-jni"
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib
    find target -name "libsignal_jni${stdenv.hostPlatform.extensions.sharedLibrary}" | head -1 | while read f; do
      install -Dm755 "$f" "$out/lib/$(basename "$f")"
    done
    runHook postInstall
  '';

  meta = {
    description = "Signal Protocol JNI native library";
    homepage = "https://github.com/signalapp/libsignal";
    license = lib.licenses.agpl3Only;
    platforms = lib.platforms.unix;
  };
})
