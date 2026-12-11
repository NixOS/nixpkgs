{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
<<<<<<< HEAD
<<<<<<< HEAD
  makeWrapper,
=======
<<<<<<< HEAD
  makeWrapper,
=======
  makeBinaryWrapper,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  makeBinaryWrapper,
=======
  makeWrapper,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  xdg-utils,
  dbus,
  getconf,
  glibc,
  libxrandr,
  libx11,
  libxext,
  libxdamage,
  libxtst,
  libsm,
  libxfixes,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  coreutils,
  libsForQt5,
  icu63,
  nss,
  minizip,
  pipewire,
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  libxkbfile,
  libxshmfence,
  libxi,
  libice,
  libglvnd,
  wayland,
  glib,
  expat,
  fontconfig,
  freetype,
  coreutils,
  icu63,
  nss,
  pipewire,
  nixosTests,
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  coreutils,
  libsForQt5,
  icu63,
  nss,
  minizip,
  pipewire,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "teamviewer";
  # teamviewer itself has not development files but the dev output removes propagated other dev outputs from runtime
  outputs = [
    "out"
    "dev"
  ];
<<<<<<< HEAD
<<<<<<< HEAD
  version = "15.82.6";
=======
<<<<<<< HEAD
  version = "15.82.6";
=======
  version = "15.84.8";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "15.84.8";
=======
  version = "15.82.6";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src =
    let
      base_url = "https://dl.teamviewer.com/download/linux/version_${lib.versions.major finalAttrs.version}x";
    in
    {
      x86_64-linux = fetchurl {
        url = "${base_url}/teamviewer_${finalAttrs.version}_amd64.deb";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        hash = "sha256-e4SVSyiOqRXcROnQUGrrcMYqFsG3uRnNGFqxHF8zRRI=";
      };
      aarch64-linux = fetchurl {
        url = "${base_url}/teamviewer_${finalAttrs.version}_arm64.deb";
        hash = "sha256-o92OwxdK+CuKxm3zY15rXg29wZLxfAYWCP+UhAH6LMY=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
        hash = "sha256-bJM7E3tWighO7BKdkgPBQ02JLacrGhCgwEK/0Ny73h8=";
      };
      aarch64-linux = fetchurl {
        url = "${base_url}/teamviewer_${finalAttrs.version}_arm64.deb";
        hash = "sha256-JlKm7cwBsBqCMQda8GJtfEy37tmVFhuEBuqN4SO6rJQ=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
        hash = "sha256-e4SVSyiOqRXcROnQUGrrcMYqFsG3uRnNGFqxHF8zRRI=";
      };
      aarch64-linux = fetchurl {
        url = "${base_url}/teamviewer_${finalAttrs.version}_arm64.deb";
        hash = "sha256-o92OwxdK+CuKxm3zY15rXg29wZLxfAYWCP+UhAH6LMY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      };
    }
    .${stdenv.hostPlatform.system} or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  unpackPhase = ''
    ar x $src
    tar xf data.tar.*
  '';

  nativeBuildInputs = [
    autoPatchelfHook
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    makeWrapper
    libsForQt5.wrapQtAppsHook
  ];
  buildInputs = [
    minizip
    icu63
    nss
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    makeBinaryWrapper
  ];
  buildInputs = [
    stdenv.cc.cc.lib
    icu63
    nss
    # Libraries needed by TeamViewer's bundled Qt 6.
    dbus
    expat
    fontconfig
    freetype
    glib
    libglvnd
    libice
    libsm
    libxext
    libxi
    libxkbfile
    libxshmfence
    wayland
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    makeWrapper
    libsForQt5.wrapQtAppsHook
  ];
  buildInputs = [
    minizip
    icu63
    nss
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  installPhase = ''
    mkdir -p $out/share/teamviewer $out/bin $out/share/applications
    cp -a opt/teamviewer/* $out/share/teamviewer
    rm -R \
      $out/share/teamviewer/logfiles \
      $out/share/teamviewer/config \
      $out/share/teamviewer/tv_bin/script/{teamviewer_setup,teamviewerd.sysv,teamviewerd.service,teamviewerd.*.conf,tv-delayed-start.sh}

<<<<<<< HEAD
<<<<<<< HEAD
    # Teamviewer packages its own qt library files. So do not use nixpkgs qt files. These will cause issues
    # See https://github.com/NixOS/nixpkgs/issues/321333
=======
<<<<<<< HEAD
<<<<<<< HEAD
    # Teamviewer packages its own qt library files. So do not use nixpkgs qt files. These will cause issues
    # See https://github.com/NixOS/nixpkgs/issues/321333
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # wrapstdc++ derives the executable name from $0, which wrapProgram changes.
    # Link directly to the binaries (also used by tvw_libcheck) and let
    # autoPatchelfHook resolve the C++ runtime from Nixpkgs.
    find "$out/share/teamviewer/tv_bin" -lname '*/wrapstdc++' | while IFS= read -r launcher; do
      ln -sfn "_$(basename "$launcher")" "$launcher"
      assertExecutable "$launcher"
    done
    rm "$out/share/teamviewer/tv_bin/script/wrapstdc++" \
      "$out/share/teamviewer/tv_bin/lib"/{libstdc++.so.*,libgcc_s.so.1}

    # The legacy wl-shell plugin needs libQt6WlShellIntegration.so.6, which TeamViewer omits.
    rm "$out/share/teamviewer/tv_bin/RTlib/qt/plugins/wayland-shell-integration/libwl-shell-plugin.so"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    # Teamviewer packages its own qt library files. So do not use nixpkgs qt files. These will cause issues
    # See https://github.com/NixOS/nixpkgs/issues/321333
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    ln -s $out/share/teamviewer/tv_bin/script/teamviewer $out/bin
    ln -s $out/share/teamviewer/tv_bin/teamviewerd $out/bin
    ln -s $out/share/teamviewer/tv_bin/desktop/com.teamviewer.*.desktop $out/share/applications
    ln -s /var/lib/teamviewer $out/share/teamviewer/config
    ln -s /var/log/teamviewer $out/share/teamviewer/logfiles
    ln -s ${xdg-utils}/bin $out/share/teamviewer/tv_bin/xdg-utils

    declare in_script_dir="./opt/teamviewer/tv_bin/script"

    install -d "$out/share/dbus-1/services"
    install -m 644 "$in_script_dir/com.teamviewer.TeamViewer.service" "$out/share/dbus-1/services"
    substituteInPlace "$out/share/dbus-1/services/com.teamviewer.TeamViewer.service" \
      --replace-fail '/opt/teamviewer/tv_bin/TeamViewer' \
        "$out/share/teamviewer/tv_bin/TeamViewer"
    install -m 644 "$in_script_dir/com.teamviewer.TeamViewer.Desktop.service" "$out/share/dbus-1/services"
    substituteInPlace "$out/share/dbus-1/services/com.teamviewer.TeamViewer.Desktop.service" \
      --replace-fail '/opt/teamviewer/tv_bin/TeamViewer_Desktop' \
        "$out/share/teamviewer/tv_bin/TeamViewer_Desktop"

    install -d "$out/share/dbus-1/system.d"
    install -m 644 "$in_script_dir/com.teamviewer.TeamViewer.Daemon.conf" "$out/share/dbus-1/system.d"

    install -d "$out/share/polkit-1/actions"
    install -m 644 "$in_script_dir/com.teamviewer.TeamViewer.policy" "$out/share/polkit-1/actions"
    substituteInPlace "$out/share/polkit-1/actions/com.teamviewer.TeamViewer.policy" \
      --replace '/opt/teamviewer/tv_bin/script/execscript' \
        "$out/share/teamviewer/tv_bin/script/execscript"

    mkdir -p $out/share/icons/hicolor/scalable/apps
    ln -s $out/share/teamviewer/tv_bin/desktop/TeamViewer.svg $out/share/icons/hicolor/scalable/apps/TeamViewer.svg

    sed -i "s,/opt/teamviewer,$out/share/teamviewer,g" $out/share/teamviewer/tv_bin/desktop/com.teamviewer.*.desktop

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    substituteInPlace "$out/share/teamviewer/tv_bin/desktop/teamvieweruri.desktop" \
      --replace-fail '/opt/teamviewer/tv_bin/script/teamviewer --url "%u"' "$out/bin/teamviewer --url %u"
    ln -s "$out/share/teamviewer/tv_bin/desktop/teamvieweruri.desktop" "$out/share/applications"

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    substituteInPlace $out/share/teamviewer/tv_bin/script/tvw_aux \
      --replace '/lib64/ld-linux-x86-64.so.2' '${glibc.out}/lib/ld-linux-x86-64.so.2'
    substituteInPlace $out/share/teamviewer/tv_bin/script/tvw_config \
      --replace '/var/run/' '/run/'
  '';

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      getconf
      coreutils
    ])

    "--prefix"
    "LD_LIBRARY_PATH"
    ":"
    (lib.makeLibraryPath [
      libxrandr
      libx11
      libxext
      libxdamage
      libxtst
      libsm
      libxfixes
      dbus
      icu63
      # dlopen'd by TeamViewer_Desktop for the Wayland ScreenCast portal
      pipewire
    ])
  ];

  postFixup = ''
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    wrapProgram $out/share/teamviewer/tv_bin/teamviewerd ''${makeWrapperArgs[@]}
    # tv_bin/script/teamviewer runs tvw_main which runs tv_bin/TeamViewer
    wrapProgram $out/share/teamviewer/tv_bin/script/teamviewer ''${makeWrapperArgs[@]} ''${qtWrapperArgs[@]}
    wrapProgram $out/share/teamviewer/tv_bin/teamviewer-config ''${makeWrapperArgs[@]} ''${qtWrapperArgs[@]}
    wrapProgram $out/share/teamviewer/tv_bin/TeamViewer_Desktop ''${makeWrapperArgs[@]} ''${qtWrapperArgs[@]}
  '';

  dontStrip = true;
  dontWrapQtApps = true;
  preferLocalBuild = true;

  passthru.updateScript = ./update-teamviewer.sh;
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    concatTo wrapperArgs makeWrapperArgs
    wrapProgram "$out/share/teamviewer/tv_bin/teamviewerd" "''${wrapperArgs[@]}"

    # Use TeamViewer's bundled Qt and keep its desktop data on the search path.
    wrapperArgs+=(--prefix XDG_DATA_DIRS : "$out/share")

    # tv_bin/script/teamviewer runs tvw_main which runs tv_bin/TeamViewer
    wrapProgram "$out/share/teamviewer/tv_bin/script/teamviewer" "''${wrapperArgs[@]}"
    wrapProgram "$out/share/teamviewer/tv_bin/teamviewer-config" "''${wrapperArgs[@]}"
    wrapProgram "$out/share/teamviewer/tv_bin/TeamViewer_Desktop" "''${wrapperArgs[@]}"
  '';

  # The bundled QML plugins are outside stdenv's default strip directories.
  stripDebugList = [ "share/teamviewer/tv_bin/RTlib/qt/qml" ];

  preferLocalBuild = true;

  passthru.updateScript = ./update-teamviewer.sh;
  passthru.tests.daemon = nixosTests.teamviewer;
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    wrapProgram $out/share/teamviewer/tv_bin/teamviewerd ''${makeWrapperArgs[@]}
    # tv_bin/script/teamviewer runs tvw_main which runs tv_bin/TeamViewer
    wrapProgram $out/share/teamviewer/tv_bin/script/teamviewer ''${makeWrapperArgs[@]} ''${qtWrapperArgs[@]}
    wrapProgram $out/share/teamviewer/tv_bin/teamviewer-config ''${makeWrapperArgs[@]} ''${qtWrapperArgs[@]}
    wrapProgram $out/share/teamviewer/tv_bin/TeamViewer_Desktop ''${makeWrapperArgs[@]} ''${qtWrapperArgs[@]}
  '';

  dontStrip = true;
  dontWrapQtApps = true;
  preferLocalBuild = true;

  passthru.updateScript = ./update-teamviewer.sh;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  meta = {
    homepage = "https://www.teamviewer.com";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    description = "Desktop sharing application, providing remote support and online meetings";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    maintainers = with lib.maintainers; [
      jraygauthier
      gador
      c4patino
    ];
  };
})
