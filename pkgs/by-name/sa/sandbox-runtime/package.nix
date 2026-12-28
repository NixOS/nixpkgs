{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,

  # runtime dependencies
  ripgrep,
  which,
  # linux-only
  bubblewrap,
  socat,
  pkgsStatic,

  versionCheckHook,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "sandbox-runtime";
  version = "0.0.84";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "anthropics";
    repo = "sandbox-runtime";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QgUfIEF83XEmQzLOXjPwGh6T5zJj5uHG/Q3duxlFfTc=";
  };

  npmDepsHash = "sha256-iHuClEHotxIzuN1HDUExwBvonfEgpA90ocjJZNOT3wU=";

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    stdenv.cc
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    pkgsStatic.libseccomp
    stdenv.cc.libc.static
  ];

  # node can't resolve .ts from .js
  postBuild = lib.optionalString stdenv.hostPlatform.isLinux ''
    substituteInPlace vendor/seccomp/build.ts \
      --replace-fail \
        "../build-common.js" \
        "../build-common.ts" \
      --replace-fail \
        gcc \
        cc

    node vendor/seccomp/build.ts
  '';

  postFixup =
    let
      runtimeDeps = [
        ripgrep
        which
      ]
      ++ lib.optionals stdenv.hostPlatform.isLinux [
        bubblewrap
        socat
      ];
    in
    ''
      wrapProgram $out/bin/srt \
        --prefix PATH : ${lib.makeBinPath runtimeDeps}
    '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Lightweight sandboxing tool for enforcing filesystem and network restrictions on arbitrary processes at the OS level, without requiring a container";
    changelog = "https://github.com/anthropics/sandbox-runtime/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/anthropics/sandbox-runtime";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    mainProgram = "srt";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
