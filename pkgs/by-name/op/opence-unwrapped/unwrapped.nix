{
  lib,
  clangStdenv,
  fetchFromGitHub,
  gitUpdater,
  ninja,
  python3,
  runCommand,
  sdl3,
  versionCheckHook,
}:

clangStdenv.mkDerivation (finalAttrs: {
  pname = "opence-unwrapped";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "410";
=======
<<<<<<< HEAD
  version = "410";
=======
  version = "534";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "534";
=======
  version = "410";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  strictDeps = true;
  __structuredAttrs = true;

  env.HALO_BUILD_NUMBER = finalAttrs.version;

  src = fetchFromGitHub {
    owner = "OpenCommunityEdition";
    repo = "OpenCE";
    tag = "build-${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-ZFQe5v/TvV459/+3/fnzQiKE8vvfdipKpQOwU7gKGFA=";
=======
<<<<<<< HEAD
    hash = "sha256-ZFQe5v/TvV459/+3/fnzQiKE8vvfdipKpQOwU7gKGFA=";
=======
    hash = "sha256-FfbHmAOK17wqO6MqRlH3AwDXdNgaOuGLeuvcocrJfKk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-FfbHmAOK17wqO6MqRlH3AwDXdNgaOuGLeuvcocrJfKk=";
=======
    hash = "sha256-ZFQe5v/TvV459/+3/fnzQiKE8vvfdipKpQOwU7gKGFA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [ ./extract-xiso.patch ];

  nativeBuildInputs = [
    ninja
    python3
  ];

  buildInputs = [ sdl3 ];

  # The Xbox compatibility header redefines __inline to static inline, which
  # conflicts with the extern inline functions in glibc's fortified headers.
  hardeningDisable = [ "fortify" ];

  postPatch = ''
    # Use the architecture selected by stdenv. Upstream's --portable also
    # downloads a Debian sysroot and builds its own SDL, which we do not need.
    substituteInPlace tools/linux_build.py \
      --replace-fail '"-march=native"' '""' \
      --replace-fail '--target=i686-linux-gnu' '--target=${clangStdenv.hostPlatform.config}'

    # Keep the release number, but let Nix manage updates for clients and servers.
    substituteInPlace port/linux/src/updater.c \
      --replace-fail 'HALO_BUILD_NUMBER <= 0' '1 /* Updates are managed by Nix. */'
  '';

  configurePhase = ''
    runHook preConfigure

    python configure.py --linux-cc "$CC" --release --pgo=off --lto=off

    runHook postConfigure
  '';

  ninjaFlags = [ "linux" ];

  installPhase = ''
    runHook preInstall

    install -Dm755 build/linux/halo "$out/libexec/opence/halo"
    install -m644 build/linux/{brokers,masters}.txt "$out/libexec/opence/"
    mkdir -p "$out/bin"
    ln -s ../libexec/opence/halo "$out/bin/opence"
    install -Dm644 port/assets/icon/opence-icon-256.png \
      "$out/share/icons/hicolor/256x256/apps/opence.png"

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = gitUpdater { rev-prefix = "build-"; };

  meta = {
    description = "Open source port of Halo: Combat Evolved for the original Xbox";
    homepage = "https://github.com/OpenCommunityEdition/OpenCE";
    changelog = "https://github.com/OpenCommunityEdition/OpenCE/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Plus;
    maintainers = [ lib.maintainers.ulysseszhan ];
    platforms = [
      "i686-linux"
      "x86_64-linux"
    ];
    mainProgram = "opence";
  };
})
