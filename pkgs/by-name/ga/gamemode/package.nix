{
  lib,
  stdenv,
  fetchFromGitHub,
  pkgsi686Linux,
  makeBinaryWrapper,
  meson,
  ninja,
  pkg-config,
  bashNonInteractive,
  dbus,
  inih,
  systemdLibs,
  appstream,
  versionCheckHook,
  findutils,
  gawk,
  procps,
  testers,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gamemode";
  version = "1.8.2";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "FeralInteractive";
    repo = "gamemode";
    tag = finalAttrs.version;
    hash = "sha256-V0rewbSVOGFqJqXyCz4jXpuDM0EfjdkpGPl+WdDwI5I=";
  };

  outputs = [
    "out"
    "dev"
    "lib"
    "man"
  ];

  patches = [
    # Add @libraryPath@ template variable to fix loading the PRELOAD library
    ./preload-nix-workaround.patch
  ];

  postPatch = ''
    substituteInPlace data/gamemoderun \
      --subst-var-by libraryPath ${
        lib.makeLibraryPath (
          [
            (placeholder "lib")
          ]
          ++ lib.optionals (stdenv.hostPlatform.system == "x86_64-linux") [
            # Support wrapping 32bit applications on a 64bit linux system
            pkgsi686Linux.gamemode.lib
          ]
        )
      }
  '';

  nativeBuildInputs = [
    makeBinaryWrapper
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    bashNonInteractive
    dbus
    inih
    systemdLibs
  ];

  mesonFlags = [
    (lib.mesonOption "with-pam-limits-dir" "etc/security/limits.d")
    (lib.mesonOption "with-systemd-user-unit-dir" "lib/systemd/user")
    (lib.mesonOption "with-systemd-group-dir" "lib/sysusers.d")

    # The meson builder installs internal executables to $lib/lib by
    # default, but they should be installed to "$out". It's also more
    # appropriate to install these executables under a libexec
    # directory instead of lib.
    "--libexecdir=libexec"
  ];

  doCheck = true;
  nativeCheckInputs = [
    appstream
  ];
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = "${placeholder "out"}/bin/gamemoded";

  # Add $lib/lib to the rpath of everything below since
  # they use dlopen to load libgamemode. Can't use makeWrapper since
  # it would break the security wrapper in the NixOS module.
  postFixup = ''
    for bin in "$out/bin/gamemoded" "$out/bin/gamemode-simulate-game" "$lib/lib/libgamemodeauto.so"; do
      patchelf --set-rpath "$lib/lib:$(patchelf --print-rpath "$bin")" "$bin"
    done

    wrapProgram "$out/bin/gamemodelist" \
      --prefix PATH : ${
        lib.makeBinPath [
          findutils
          gawk
          procps
        ]
      }
  '';

  passthru = {
    tests.pkg-config = testers.hasPkgConfigModules { package = finalAttrs.finalPackage; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Optimise Linux system performance on demand";
    homepage = "https://feralinteractive.github.io/gamemode";
    changelog = "https://github.com/FeralInteractive/gamemode/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ kira-bruneau ];
    platforms = lib.platforms.linux;
    mainProgram = "gamemoderun"; # Requires NixOS module to run
    pkgConfigModules = [
      "gamemode"
      "libgamemodeauto"
    ];
  };
})
