{
  lib,
  buildGoModule,
  buildNpmPackage,
  buildPackages,
  cargo-tauri,
  copyDesktopItems,
  fetchFromGitHub,
  glib-networking,
  iproute2,
  iptables,
  libayatana-appindicator,
  makeBinaryWrapper,
  makeDesktopItem,
  nftables,
  nix-update-script,
  nixosTests,
  openssl,
  pkg-config,
  rustPlatform,
  stdenv,
  unzip,
  webkitgtk_4_1,
  wrapGAppsHook3,
  zip,
}:

let
  version = "2.2.9";

  nodejsPython = buildPackages.nodejs.python.withPackages (ps: [ ps.setuptools ]);

  src = fetchFromGitHub {
    owner = "safing";
    repo = "portmaster";
    tag = "v${version}";
    hash = "sha256-Cz47Tlxc4HLDoRPN4kds53dYfpCQc7NIggYXM8cgWII=";
  };

  portmasterUI = buildNpmPackage {
    pname = "portmaster-ui";
    inherit version src;

    # The main UI is served by portmaster-core; the smaller bootstrap UI is
    # embedded into the Tauri desktop executable.
    outputs = [
      "out"
      "tauri"
    ];

    sourceRoot = "${src.name}/desktop/angular";
    npmDepsHash = "sha256-oFo1jXgCSgZYO4NZkVDkeUwI01MsOnw41fyubtGn3Vo=";

    nativeBuildInputs = [ nodejsPython ];

    # node-gyp 9 still imports distutils. Point it at the setuptools-backed
    # Python environment explicitly because buildNpmPackage also adds Node's
    # bare Python interpreter to PATH.
    env.PYTHON = lib.getExe nodejsPython;

    postPatch = ''
      # Assets are provided by the separate assets.zip module.
      rm assets
    '';

    postBuild = ''
      NODE_ENV=production npm run ng -- build --configuration production tauri-builtin
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out $tauri
      mv dist/tauri-builtin/* $tauri/
      rmdir dist/tauri-builtin
      cp -r dist/* $out/

      runHook postInstall
    '';

    dontFixup = true;
  };

  portmasterDesktop = rustPlatform.buildRustPackage (finalAttrs: {
    pname = "portmaster-desktop";
    inherit version src;

    cargoHash = "sha256-GkuG610sJ2MyS+U6McRxr7JenV2Vxd9IhYOJ0YqtwdE=";
    cargoRoot = "desktop/tauri/src-tauri";
    buildAndTestSubdir = finalAttrs.cargoRoot;

    postPatch = ''
      # libappindicator-sys loads AppIndicator with dlopen, so the dependency
      # cannot be discovered and patched automatically.
      substituteInPlace $cargoDepsCopy/*/libappindicator-sys-*/src/lib.rs \
        --replace-fail \
          "libayatana-appindicator3.so.1" \
          "${libayatana-appindicator}/lib/libayatana-appindicator3.so.1"

      # Fixes the build with Rust 1.100, as wl-clipboard-rs 0.8.2 does.
      substituteInPlace $cargoDepsCopy/*/wl-clipboard-rs-0.8.1/src/copy.rs \
        --replace-fail \
          "let result: Result<_, _> = results" \
          "let result: Result<(), _> = results"
    '';

    nativeBuildInputs = [
      cargo-tauri.hook
      pkg-config
      wrapGAppsHook3
    ];

    buildInputs = [
      glib-networking
      libayatana-appindicator
      openssl
      webkitgtk_4_1
    ];

    preBuild = ''
      mkdir -p desktop/angular/dist
      ln -s ${portmasterUI.tauri} desktop/angular/dist/tauri-builtin
    '';

    # The final package creates the distribution archives itself. Use Tauri to
    # build the desktop executable without reproducing upstream's deb bundle.
    tauriBuildFlags = [ "--no-bundle" ];

    installPhase = ''
      runHook preInstall

      install -Dm755 \
        target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/portmaster \
        $out/bin/portmaster

      runHook postInstall
    '';

    # The XDG tests initialize GTK and require a display server.
    doCheck = false;

    # The final package wraps the binary after placing it in Portmaster's
    # trusted binary directory.
    dontWrapGApps = true;
  });
in
buildGoModule (finalAttrs: {
  pname = "portmaster";
  inherit version src;

  __structuredAttrs = true;

  patches = [
    # Portmaster documents --bin-dir as read-only capable. Accept Nix's 0555
    # store directory instead of trying to change its permissions.
    ./allow-read-only-bin-dir.patch
    # Nix owns the program files. Intelligence updates remain enabled and are
    # written below the service's state directory.
    ./disable-software-updates.patch
  ];

  vendorHash = "sha256-sxjARIwy46mJhqgrafj+nGG231Vvq4/iuC+ECXyAU9U=";

  nativeBuildInputs = [
    copyDesktopItems
    makeBinaryWrapper
    wrapGAppsHook3
    zip
  ];

  buildInputs = [
    glib-networking
    libayatana-appindicator
    openssl
    webkitgtk_4_1
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "portmaster";
      desktopName = "Portmaster";
      genericName = "Application Firewall";
      exec = "portmaster";
      icon = "portmaster";
      comment = "Free and open-source application firewall";
      categories = [ "System" ];
      startupWMClass = "portmaster";
      terminal = false;
    })
  ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/safing/portmaster/base/info.version=${version}"
    "-X github.com/safing/portmaster/base/info.buildSource=nixpkgs"
  ];

  subPackages = [ "cmds/portmaster-core" ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib/portmaster

    install -m755 $GOPATH/bin/portmaster-core $out/lib/portmaster/
    install -m755 ${portmasterDesktop}/bin/portmaster $out/lib/portmaster/

    # Add the files in a fixed order to make the archives reproducible.
    pushd ${portmasterUI}
    find . -mindepth 1 -printf '%P\n' | LC_ALL=C sort | zip -q -9 -X -@ $out/lib/portmaster/portmaster.zip
    popd

    pushd assets/data
    find . -mindepth 1 -printf '%P\n' | LC_ALL=C sort | zip -q -9 -X -@ $out/lib/portmaster/assets.zip
    popd

    for size in 128 256 512; do
      install -Dm644 \
        "assets/data/icons/pm_dark_''${size}.png" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/portmaster.png"
    done
    install -Dm644 assets/data/icons/pm_light_contrast.svg \
      "$out/share/icons/hicolor/scalable/apps/portmaster.svg"

    install -Dm644 packaging/linux/portmaster-autostart.desktop \
      "$out/etc/xdg/autostart/portmaster.desktop"
    substituteInPlace "$out/etc/xdg/autostart/portmaster.desktop" \
      --replace-fail \
        '/usr/bin/portmaster --with-prompts --with-notifications --background' \
        "$out/bin/portmaster --background"

    runHook postInstall
  '';

  preFixup = ''
    substituteInPlace "$out/share/applications/portmaster.desktop" \
      --replace-fail 'Exec=portmaster' "Exec=$out/bin/portmaster"

    # portmaster-core recognises its UI by the exact path <bin-dir>/portmaster,
    # so the real executable stays there and the wrapper goes to bin/.
    makeWrapper "$out/lib/portmaster/portmaster" "$out/bin/portmaster" \
      --inherit-argv0 "''${gappsWrapperArgs[@]}"

    makeWrapper "$out/lib/portmaster/portmaster-core" "$out/bin/portmaster-core" \
      --prefix PATH : ${
        lib.makeBinPath [
          iptables
          iproute2
          nftables
        ]
      }
  '';

  # The desktop executable is wrapped explicitly in preFixup.
  dontWrapGApps = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ unzip ];
  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/portmaster-core version | grep -F 'Portmaster ${version}'
    unzip -tq $out/lib/portmaster/portmaster.zip
    unzip -tq $out/lib/portmaster/assets.zip
    unzip -Z1 $out/lib/portmaster/portmaster.zip | grep -Fx index.html
    unzip -Z1 $out/lib/portmaster/assets.zip > assets.list
    grep -q '^img/flags/' assets.list
    # A negated command doesn't trigger set -e, but a failing subshell does.
    (! grep -q '^data/' assets.list)
    test -x $out/lib/portmaster/portmaster
    grep -qaF \
      '${libayatana-appindicator}/lib/libayatana-appindicator3.so.1' \
      $out/lib/portmaster/portmaster

    runHook postInstallCheck
  '';

  passthru = {
    inherit portmasterDesktop portmasterUI;

    tests = { inherit (nixosTests) portmaster; };

    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "portmasterUI"
        "--subpackage"
        "portmasterDesktop"
      ];
    };
  };

  meta = {
    description = "Free and open-source application firewall";
    homepage = "https://safing.io/portmaster/";
    changelog = "https://github.com/safing/portmaster/releases/tag/v${version}";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      WitteShadovv
      azahi
      nyabinary
    ];
    mainProgram = "portmaster";
  };
})
