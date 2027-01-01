{
  lib,
  callPackage,
  rustPlatform,
  buildGoModule,
  fetchFromGitHub,
  gitMinimal,
  libghostty-vt,
  cef-binary,
  stdenv,
  cmake,
  ninja,
  pkg-config,
  alsa-lib,
  dbus,
  fontconfig,
  freetype,
  libdrm,
  libgbm,
  libGL,
  libx11,
  libxcb,
  libxi,
  libxkbcommon,
  libxrandr,
  openssl,
  vulkan-loader,
  wayland,
  zstd,
  makeDesktopItem,
  copyDesktopItems,
}:
let
  version = "0.1.111";
  src = fetchFromGitHub {
    owner = "usezoes";
    repo = "zoes";
    tag = "v${version}";
    hash = "sha256-EHbYLtUszEDJkOpvy8vMyI15rsFeNSdH6GdmdHJL9UY=";
  };

  linkGhostty = ''
    mkdir -p third_party/ghostty
    ln -s ${ghostty.dev} third_party/ghostty/zig-out-linux-amd64
  '';

  pocketd = buildGoModule {
    preConfigure = linkGhostty;
    nativeCheckInputs = [ gitMinimal ];
    pname = "pocketd";
    inherit version src;
    modRoot = "packages/pocketd";
    subPackages = [ "cmd/pocketd" ];
    vendorHash = "sha256-uydMb8TTA4UXdJIy3u8QuDxRGTjiiRBNxOFcFC/8g1Q=";
    ldflags = [
      "-s"
      "-w"
      "-X main.version=${version}"
      "-X pocketd/internal/config.channel=release"
    ];
    meta.license = lib.licenses.sustainableUse;
  };

  # scripts/build-ghostty.sh
  ghostty = libghostty-vt.overrideAttrs {
    version = "0.1.0-unstable-2026-11-03";
    src = fetchFromGitHub {
      owner = "ghostty-org";
      repo = "ghostty";
      rev = "c7f68a7f48c6a5b357689eb8c2328bc2dab5d8ed";
      hash = "sha256-+QMayO7EreQjC45r6qGx9kHkNvPZz0xpsuuYsIDR0tU=";
    };
    deps = callPackage ./ghostty-deps.nix { name = "zoes-ghostty-deps"; };
    postFixup = "";
  };

  # packages/desktop/Cargo.lock: cef-dll-sys 158.1.0+158.0.7
  cef =
    (cef-binary.override {
      version = "158.0.7";
      gitRevision = "8900448";
      chromiumVersion = "158.0.8127.108";
      srcHashes.x86_64-linux = "sha256-wwANHEBdCD7MhgeQihwhGh6gacIIoSneMtH99GI4EIU=";
    }).overrideAttrs
      (final: {
        postInstall = ''
          ln -s "$out"/Resources/* "$out/Release/"
          ln -s "$out"/{CMakeLists.txt,cmake,include,libcef_dll} "$out/Release/"
          echo '${
            builtins.toJSON {
              type = "minimal";
              name = final.src.name;
              sha1 = "8254a68ce46a6eff19c76ad964dcab5f5d50b02d";
            }
          }' > "$out/Release/archive.json"
        '';
      });
  cefPath = "${cef}/Release";
in
rustPlatform.buildRustPackage {
  __structuredAttrs = true;

  pname = "zoes";
  inherit version src;
  cargoRoot = "packages/desktop";
  buildAndTestSubdir = "packages/desktop";
  cargoHash = "sha256-wUV0zJKNyiRUamyBz08sgt2sxW+1E5paqV6HknCUsBU=";
  cargoBuildFlags = [
    "-p"
    "pocket"
  ];
  buildFeatures = [ "cef" ];
  cargoTestFlags = [
    "-p"
    "term"
    "-p"
    "channel"
  ];
  checkFeatures = [ ];
  preCheck = ''
    unset ANYWHERE_CHANNEL ANYWHERE_VERSION
  '';

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    rustPlatform.bindgenHook
    copyDesktopItems
  ];
  dontUseCmakeConfigure = true;
  dontUseNinjaBuild = true;
  dontUseNinjaCheck = true;
  buildInputs = [
    alsa-lib
    dbus
    fontconfig
    freetype
    libdrm
    libgbm
    libGL
    libx11
    libxcb
    libxi
    libxkbcommon
    libxrandr
    openssl
    vulkan-loader
    wayland
    zstd
  ];

  env = {
    ANYWHERE_CHANNEL = "release";
    ANYWHERE_VERSION = version;
    CEF_PATH = cefPath;
  };

  postPatch = linkGhostty + ''
    substituteInPlace packages/desktop/crates/daemon/src/service/bundled.rs \
      --replace-fail 'let exe = exe.to_string_lossy();' 'let exe = "zoes-desktop";' \
      --replace-fail 'autostart_entry(&exe.to_string_lossy(),' 'autostart_entry("zoes-desktop",'
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "dev.mingo.anywhere";
      desktopName = "Zoes";
      exec = "zoes-desktop";
      icon = "dev.mingo.anywhere";
      categories = [ "Development" ];
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 target/${stdenv.hostPlatform.rust.rustcTarget}/release/pocket-desktop "$out/bin/zoes-desktop"
    ln -s ${pocketd}/bin/pocketd "$out/bin/pocketd"
    install -Dm644 packages/desktop/assets/AppIcon.png "$out/share/icons/hicolor/512x512@2/apps/dev.mingo.anywhere.png"
    install -Dm644 -t "$out/share/doc/zoes" LICENSE NOTICE packages/desktop/THIRD_PARTY.md
    runHook postInstall
  '';

  postFixup = ''
    patchelf --add-rpath "${
      lib.makeLibraryPath [
        vulkan-loader
        wayland
        libGL
      ]
    }:${cefPath}" "$out/bin/zoes-desktop"
  '';

  meta = {
    description = "Desktop workspace for coding agents";
    homepage = "https://zoes.dev";
    license = lib.licenses.sustainableUse;
    maintainers = [ lib.maintainers.vk-hr ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "zoes-desktop";
  };
}
