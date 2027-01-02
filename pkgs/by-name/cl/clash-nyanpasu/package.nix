{
  lib,
  fetchFromGitHub,
  fetchurl,
  callPackage,
  rustPlatform,
  cargo,
  cargo-tauri,
  rustc,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_11,
  nodejs,
  jq,
  brotli,
  pkg-config,
  wrapGAppsHook3,

  glib,
  glib-networking,
  gtk3,
  libayatana-appindicator,
  librsvg,
  openssl,
  vulkan-loader,
  webkitgtk_4_1,
  aws-lc,

  mihomo,
  clash-rs,
  dbip-country-lite,
  v2ray-geoip,
  v2ray-domain-list-community,

  withMihomo ? true,
  withClashRs ? true,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "clash-nyanpasu";
  version = "2.0.1";
  src = fetchFromGitHub {
    owner = "libnyanpasu";
    repo = "clash-nyanpasu";
    rev = "518bf49843e1f735380e11da1ebe2a85eb8ce8c6";
    hash = "sha256-kp1xruOd4/mFSHw8vG4eeX39myAq06Uqhm2cv6SaL0s=";
    fetchSubmodules = true;
  };

  __structuredAttrs = true;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname src;
    pnpm = pnpm_11;
    fetcherVersion = 4;
    hash = "sha256-xqSv3jU7646OtcrvDCSukVXGzlmrApr6+cW9IJPWRro=";
  };

  cargoRoot = "backend";
  cargoHash = "sha256-yvvu5ee58/MaPUEsSpJbmx99qPKtWyjdGE6NadLHadw=";
  env.RUSTC_BOOTSTRAP = 1;

  nativeBuildInputs = [
    cargo
    cargo-tauri.hook
    rustc
    pnpmConfigHook
    pnpm_11
    nodejs
    jq
    brotli
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    glib
    glib-networking
    gtk3
    libayatana-appindicator
    librsvg
    openssl
    webkitgtk_4_1
    aws-lc
  ];

  postPatch =
    let
      es-toolkit = fetchurl {
        url = "https://fastly.jsdelivr.net/npm/es-toolkit@1.39.10/+esm";
        hash = "sha256:1nwnwb2lyy9pschdv7j4a7ncqbmzcyaw8nws8fwxyv22m9h5g9ik";
      };
      yaml = fetchurl {
        url = "https://fastly.jsdelivr.net/npm/yaml@2.8.1/+esm";
        hash = "sha256:12vs7plkv84h850s31ywr60vsl9rgdm12fznky9wqwj46xbxq3y1";
      };
      dedent = fetchurl {
        url = "https://fastly.jsdelivr.net/npm/dedent@1.7.0/+esm";
        hash = "sha256:00k6fa73zg1kdhalzz8mpff5ry0c5lwf5bmrn3k6mlbi6jgyhgj5";
      };
      js-base64 = fetchurl {
        url = "https://fastly.jsdelivr.net/npm/js-base64@3.7.8/+esm";
        hash = "sha256:0jqcxqcina2x2agzc6mz0yw31baz2zh14ypqnwh56axgijzd2cny";
      };
    in
    ''
      # Address proc-macro network requirements
      cp ${es-toolkit} backend/boa_utils/src/module/builtin/es-toolkit.js
      cp ${yaml} backend/boa_utils/src/module/builtin/yaml.js
      cp ${dedent} backend/boa_utils/src/module/builtin/dedent.js
      cp ${js-base64} backend/boa_utils/src/module/builtin/js-base64.js
      brotli backend/boa_utils/src/module/builtin/*.js
      substituteInPlace backend/boa_utils/src/module/builtin.rs \
        --replace-fail 'include_url_bytes_with_brotli!("' 'include_bytes!("' \
        --replace-fail 'https://fastly.jsdelivr.net/npm/es-toolkit@1.39.10/+esm' 'builtin/es-toolkit.js.br' \
        --replace-fail 'https://fastly.jsdelivr.net/npm/yaml@2.8.1/+esm' 'builtin/yaml.js.br' \
        --replace-fail 'https://fastly.jsdelivr.net/npm/dedent@1.7.0/+esm' 'builtin/dedent.js.br' \
        --replace-fail 'https://fastly.jsdelivr.net/npm/js-base64@3.7.8/+esm' 'builtin/js-base64.js.br'
    '';

  preBuild =
    let
      inlangMessageFormat = fetchurl {
        url = "https://cdn.jsdelivr.net/npm/@inlang/plugin-message-format@4.6.2/dist/index.js";
        hash = "sha256-4HWYlGjFzgggrAAwBEpkWjyXmYc0ixZXuK9tcWtq1wQ=";
      };
      inlangFunctionMatcher = fetchurl {
        url = "https://cdn.jsdelivr.net/npm/@inlang/plugin-m-function-matcher@2.4.4/dist/index.js";
        hash = "sha256-RnXf/UKOuYlPO/n/SrCBcI4K5hrUzRNfGm/1AIoaqbU=";
      };
    in
    ''
      # Paraglide needs local plugins to generate translations
      cp ${inlangMessageFormat} frontend/nyanpasu/inlang-message-format.js
      cp ${inlangFunctionMatcher} frontend/nyanpasu/inlang-m-function-matcher.js
      substituteInPlace frontend/nyanpasu/project.inlang/settings.json \
        --replace-fail 'https://cdn.jsdelivr.net/npm/@inlang/plugin-message-format@4/dist/index.js' './inlang-message-format.js' \
        --replace-fail 'https://cdn.jsdelivr.net/npm/@inlang/plugin-m-function-matcher@2/dist/index.js' './inlang-m-function-matcher.js'

      # Disable updater | Don't include binary files
      jq '.bundle.createUpdaterArtifacts = false | del(.bundle.externalBin, .bundle.resources)' \
        backend/tauri/tauri.conf.json > backend/tauri/tauri.conf.json.tmp
      mv backend/tauri/tauri.conf.json.tmp backend/tauri/tauri.conf.json

      # Skip the Deno tasks for Git info and credits
      jq '.scripts["generate:git-info"] = "true" | .scripts["generate:credits"] = "true"' \
        package.json > package.json.tmp
      mv package.json.tmp package.json
      mkdir -p backend/tauri/tmp
      echo '{ "hash": "${finalAttrs.src.rev}", "author": "libnyanpasu", "time": "1970-01-01T00:00:00.000Z" }' > backend/tauri/tmp/git-info.json
    '';

  preFixup = ''
    gappsWrapperArgs+=(--prefix LD_LIBRARY_PATH : "${
      lib.makeLibraryPath (finalAttrs.buildInputs ++ [ vulkan-loader ])
    }")
  '';

  doCheck = false;
  passthru.nyanpasu-service = callPackage ./nyanpasu-service.nix {
    inherit (finalAttrs) src version;
  };

  preInstall = "pushd backend";
  postInstall = ''
    popd
    # GTK rejects icon names containing spaces when building the system icon cache
    for icon in "$out"/share/icons/hicolor/*/apps/"Clash Nyanpasu.png"; do
      mv "$icon" "''${icon%/*}/clash-nyanpasu.png"
    done
    substituteInPlace "$out/share/applications/Clash Nyanpasu.desktop" --replace-fail 'Icon=Clash Nyanpasu' 'Icon=clash-nyanpasu'

    # Add the binary files required at runtime to replace the include binary files previously prohibited in preBuild
    ln -s ${lib.getExe finalAttrs.passthru.nyanpasu-service} "$out/bin/nyanpasu-service"
  ''
  + lib.optionalString withMihomo ''
    ln -s ${mihomo}/bin/mihomo $out/bin/mihomo
  ''
  + lib.optionalString withClashRs ''
    ln -s ${clash-rs}/bin/clash-rs $out/bin/clash-rs
  ''
  + ''
    mkdir -p $out/lib/Clash\ Nyanpasu/resources
    ln -s ${dbip-country-lite.mmdb} $out/lib/Clash\ Nyanpasu/resources/Country.mmdb
    ln -s ${v2ray-geoip}/share/v2ray/geoip.dat $out/lib/Clash\ Nyanpasu/resources/geoip.dat
    ln -s ${v2ray-domain-list-community}/share/v2ray/geosite.dat $out/lib/Clash\ Nyanpasu/resources/geosite.dat
  '';

  meta = {
    description = "A Clash desktop client, made for everyday use.";
    homepage = "https://nyanpasu.org/";
    license = lib.licenses.gpl3Plus;
    mainProgram = "Clash Nyanpasu";
    maintainers = with lib.maintainers; [
      Guanran928
      saltedfishes
    ];
    platforms = [ "x86_64-linux" ];

    # Theoretically feasible, but untested.
    # platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
