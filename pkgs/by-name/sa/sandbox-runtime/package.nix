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
  libseccomp,

  versionCheckHook,
  nix-update-script,
}:

let
  # srt looks for its seccomp helper at vendor/seccomp/{x64,arm64}/apply-seccomp
  # and, without it, leaves Unix sockets unrestricted inside the sandbox.
  seccompArch =
    {
      x86_64-linux = {
        target = "x86_64";
        dir = "x64";
      };
      aarch64-linux = {
        target = "aarch64";
        dir = "arm64";
      };
    }
    .${stdenv.hostPlatform.system} or null;
  buildSeccomp = seccompArch != null && stdenv.buildPlatform.canExecute stdenv.hostPlatform;
in
buildNpmPackage (finalAttrs: {
  pname = "sandbox-runtime";
  version = "0.0.83";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "anthropics";
    repo = "sandbox-runtime";
    tag = "v${finalAttrs.version}";
    hash = "sha256-t+Xky8dJXu11C9Zdl2dAWl5FryYGbZDTdxVTm3xOfNc=";
  };

  npmDepsHash = "sha256-di2CbKfrlpiJWUgqSmklG3Uz+yxVFsSU2kBVb0U2cy0=";

  buildInputs = lib.optionals buildSeccomp [ libseccomp ];

  # Same steps as upstream's vendor/seccomp/build.ts, which needs bun
  postBuild = lib.optionalString buildSeccomp ''
    pushd vendor/seccomp-src
    $CC -O2 -o seccomp-unix-block seccomp-unix-block.c -lseccomp
    for rules in unix namespaces; do
      ./seccomp-unix-block $rules.bpf ${seccompArch.target} $rules
    done
    {
      echo "static const unsigned char unix_block_bpf[] = {$(od -An -v -tu1 unix.bpf | xargs | tr ' ' ',')};"
      echo "static const unsigned char namespace_block_bpf[] = {$(od -An -v -tu1 namespaces.bpf | xargs | tr ' ' ',')};"
    } > unix-block-bpf.h
    $CC -O2 -I. -o apply-seccomp apply-seccomp.c
    popd
  '';

  postInstall = lib.optionalString buildSeccomp ''
    install -Dm755 vendor/seccomp-src/apply-seccomp \
      $out/lib/node_modules/@anthropic-ai/sandbox-runtime/vendor/seccomp/${seccompArch.dir}/apply-seccomp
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
