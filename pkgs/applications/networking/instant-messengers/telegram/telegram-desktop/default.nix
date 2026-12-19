{
  callPackage,
  lib,
  stdenv,
  pname ? "telegram-desktop",
  unwrapped ? callPackage ./unwrapped.nix { inherit stdenv; },
  qtbase,
  qtimageformats,
  qtsvg,
  qtwayland,
  kimageformats,
  wrapGAppsHook3,
  wrapQtAppsHook,
  enchant_2,
  geoclue2,
  glib-networking,
  webkitgtk_4_1,
  libpulseaudio,
  withWebkit ? true,
}:
let
  qtPluginPackages = [
    qtbase
    qtimageformats
    qtsvg
  ];
  # wrapQtAppsHook prepends each directory to QT_PLUGIN_PATH.
  qtPluginPaths = lib.concatMapStringsSep ", " (pkg: "${pkg}/${qtbase.qtPluginPrefix}") (
    lib.reverseList qtPluginPackages
  );
in
stdenv.mkDerivation (finalAttrs: {
  inherit pname;
  inherit (finalAttrs.unwrapped)
    version
    meta
    passthru
    stripExclude
    ;

  inherit unwrapped;

  nativeBuildInputs = [
    wrapQtAppsHook
  ]
  ++ lib.optionals withWebkit [
    wrapGAppsHook3
  ];

  buildInputs =
    qtPluginPackages
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      kimageformats
      qtwayland
    ]
    ++ lib.optionals withWebkit [
      glib-networking
    ];

  qtWrapperArgs = lib.optionals stdenv.hostPlatform.isLinux [
    "--prefix"
    "LD_LIBRARY_PATH"
    ":"
    (lib.makeLibraryPath (
      [
        geoclue2
        enchant_2
        libpulseaudio
      ]
      ++ lib.optionals withWebkit [
        webkitgtk_4_1
      ]
    ))
  ];

  dontUnpack = true;
  dontWrapGApps = true;
  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall
    cp -r "$unwrapped" "$out"
    runHook postInstall
  '';

  preFixup = lib.optionalString (stdenv.hostPlatform.isLinux && withWebkit) ''
    qtWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  postFixup =
    # On macOS 27, MenuBarAgent can reject status items after a wrapper calls
    # execv. Let Launch Services start the app directly. See #571894.
    lib.optionalString stdenv.hostPlatform.isDarwin ''
      program=${lib.escapeShellArg finalAttrs.meta.mainProgram}
      contents="$out/Applications/$program.app/Contents"
      cat > "$contents/Resources/qt.conf" <<EOF
      [Paths]
      Plugins = ${qtPluginPaths}
      EOF

      # A launch through the bin symlink fails to locate the bundle resources.
      unlink "$out/bin"
      makeQtWrapper "$contents/MacOS/$program" "$out/bin/$program"
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      wrapQtApp "$out/bin/${finalAttrs.meta.mainProgram}"
      substituteInPlace $out/share/dbus-1/services/* \
        --replace-fail "$unwrapped" "$out"
    '';
})
