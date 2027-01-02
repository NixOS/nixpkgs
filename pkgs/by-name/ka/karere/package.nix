{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchzip,
  cargo,
  meson,
  ninja,
  pkg-config,
  rustPlatform,
  rustc,
  wrapGAppsHook4,
  blueprint-compiler,
  desktop-file-utils,
  libadwaita,
  libpulseaudio,
  cef-binary,
  nix-update-script,
}:

let
  selectSystem =
    attrs:
    attrs.${stdenv.hostPlatform.system} or (throw "Unsupported system ${stdenv.hostPlatform.system}");

  # Upstream's CEF build adds H.264/AAC and fixes high idle CPU use.
  cef = cef-binary.overrideAttrs (
    finalAttrs: _: {
      pname = "karere-cef";
      # Keep in sync with cef-dll-sys in Cargo.lock.
      version = "156.0.31";

      src = fetchzip {
        url = "https://github.com/tobagin/karere/releases/download/cef-${finalAttrs.version}-proprietary-codecs/cef_binary_${finalAttrs.version}%2Bge603d97%2Bchromium-156.0.8078.100_${
          selectSystem {
            aarch64-linux = "linuxarm64";
            x86_64-linux = "linux64";
          }
        }_minimal.zip";
        hash = selectSystem {
          aarch64-linux = "sha256-BgreZrMVao+yp1kvQElosnycpcwfACkvPdr5YxDsL98=";
          x86_64-linux = "sha256-HQdjDJl4XvSOAhlEcL9aeJVeTtPogIzw/rqh+M1wcek=";
        };
      };

      # Flat layout with archive.json, as cef-dll-sys expects in CEF_PATH. CEF
      # looks up its resources next to libcef.so.
      postInstall = ''
        find $out -mindepth 1 -delete
        mv Release/* Resources/* include $out/
        echo '{"type":"minimal","name":"cef_binary_${finalAttrs.version}","sha1":""}' > $out/archive.json
        patchelf --add-rpath "${lib.makeLibraryPath [ libpulseaudio ]}" $out/libcef.so
      '';

      stripDebugList = [ "." ];
    }
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "karere";
  version = "4.7.1";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "tobagin";
    repo = "karere";
    tag = "v${finalAttrs.version}";
    hash = "sha256-d6pfV5FXJYPrKktGEjYt7D+IJqXkFbz4h/VfHC6u2Gk=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-XCOV0fKVUVk2PTM9BarwyKMv9lws+M79oXei1KNGSE0=";
  };

  # Upstream targets Flatpak, so point its /app and development paths at $out.
  postPatch = ''
    # Always take the Flatpak branch for the locale directory, as the other
    # branch looks in ./locale relative to the working directory.
    substituteInPlace src/main.rs \
      --replace-fail 'std::env::var("FLATPAK_ID").is_ok()' 'true' \
      --replace-fail '"/app/share/karere/locale"' "\"$out/share/locale\""
    substituteInPlace src/actions.rs \
      --replace-fail '"/usr".into()' "\"$out\".into()"
  '';

  nativeBuildInputs = [
    cargo
    meson
    ninja
    pkg-config
    rustPlatform.cargoSetupHook
    rustc
    wrapGAppsHook4
    blueprint-compiler
    desktop-file-utils
  ];

  buildInputs = [
    libadwaita
    finalAttrs.passthru.cef
  ];

  env.CEF_PATH = finalAttrs.passthru.cef;

  # Assert that cef-dll-sys and passthru.cef use the same CEF version.
  preConfigure = ''
    cefVersion=$(
      grep -A1 '^name = "cef-dll-sys"$' "$cargoDepsLockfile" |
        sed -nE 's/^version = ".*\+(.*)"$/\1/p'
    )

    if [ "$cefVersion" != "${finalAttrs.passthru.cef.version}" ]; then
      echo "karere: Cargo.lock wants CEF '$cefVersion', but passthru.cef is ${finalAttrs.passthru.cef.version}" >&2
      exit 1
    fi
  '';

  passthru = {
    inherit cef;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Gtk4 Whatsapp client";
    homepage = "https://github.com/tobagin/karere";
    changelog = "https://github.com/tobagin/karere/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      marcel
      aleksana
    ];
    mainProgram = "karere";
    inherit (finalAttrs.passthru.cef.meta) platforms;
  };
})
