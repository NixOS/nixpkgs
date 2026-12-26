{
  lib,
  stdenv,
  fetchurl,
  desktop-file-utils,
  gtk3,
  libx11,
  cmake,
  imagemagick,
  makeWrapper,
  pkg-config,
  perl,
  wrapGAppsHook3,
  nixosTests,
  writeScript,
  halibut,
  isMobile ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sgt-puzzles";
  version = "20261129.8291b01";

  src = fetchurl {
    url = "https://www.chiark.greenend.org.uk/~sgtatham/puzzles/puzzles-${finalAttrs.version}.tar.gz";
    hash = "sha256-ZpK9Lwickqf6kSxcbeMqWV0g6v5CLMEw8CfANJGSt+E=";
  };

  sgt-puzzles-menu = fetchurl {
    url = "https://raw.githubusercontent.com/gentoo/gentoo/720e614d0107e86fc1e520bac17726578186843d/games-puzzle/sgt-puzzles/files/sgt-puzzles.menu";
    hash = "sha256-dXbx6C5/uu0S1FxfOLJ8TjdoJ/IW9VjEsRfJ8VIHHCE=";
  };

  # Build for the host platform only, with the default deployment target
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace cmake/platforms/osx.cmake \
      --replace-fail "set(CMAKE_OSX_DEPLOYMENT_TARGET 10.6)" "" \
      --replace-fail "set(CMAKE_OSX_ARCHITECTURES arm64 x86_64)" ""
  '';

  nativeBuildInputs = [
    cmake
    halibut # For help pages
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    desktop-file-utils
    imagemagick
    perl
    pkg-config
    wrapGAppsHook3
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    makeWrapper
  ];

  env.NIX_CFLAGS_COMPILE = lib.optionalString isMobile "-DSTYLUS_BASED";

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    gtk3
    libx11
  ];

  postInstall =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      for i in  $(basename -s $out/bin/*); do

        ln -s $out/bin/$i $out/bin/sgt-puzzle-$i
        install -Dm644 icons/$i-96d24.png -t $out/share/icons/hicolor/96x96/apps/

        # Generate/validate/install .desktop files.
        echo "[Desktop Entry]" > $i.desktop
        desktop-file-install --dir $out/share/applications \
          --set-key Type --set-value Application \
          --set-key Exec --set-value $i \
          --set-key Name --set-value $i \
          --set-key Comment --set-value "${finalAttrs.meta.description}" \
          --set-key Categories --set-value "Game;LogicGame;X-sgt-puzzles;" \
          --set-key Icon --set-value $out/share/icons/hicolor/96x96/apps/$i-96d24.png \
          $i.desktop
      done

      echo "[Desktop Entry]" > sgt-puzzles.directory
      desktop-file-install --dir $out/share/desktop-directories \
        --set-key Type --set-value Directory \
        --set-key Name --set-value Puzzles \
        --set-key Icon --set-value $out/share/icons/hicolor/48x48/apps/sgt-puzzles_map \
        sgt-puzzles.directory

      install -Dm644 ${finalAttrs.sgt-puzzles-menu} -t $out/etc/xdg/menus/applications-merged/
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir -p $out/Applications
      mv $out/Puzzles.app $out/Applications/
      makeWrapper $out/Applications/Puzzles.app/Contents/MacOS/Puzzles $out/bin/sgt-puzzles
    '';

  passthru = {
    tests.sgt-puzzles = nixosTests.sgt-puzzles;
    updateScript = writeScript "update-sgt-puzzles" ''
      #!/usr/bin/env nix-shell
      #!nix-shell -i bash -p curl pcre2 common-updater-scripts

      set -eu -o pipefail

      version="$(curl -sI 'https://www.chiark.greenend.org.uk/~sgtatham/puzzles/puzzles.tar.gz' | grep -Fi Location: | pcre2grep -o1 'puzzles-([0-9a-f.]*).tar.gz')"
      update-source-version sgt-puzzles "$version"
    '';
  };

  meta = {
    description = "Simon Tatham's portable puzzle collection";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      iedame
      raskin
      tomfitzhenry
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    homepage = "https://www.chiark.greenend.org.uk/~sgtatham/puzzles/";
  };
})
