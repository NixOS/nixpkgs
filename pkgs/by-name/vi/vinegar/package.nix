{
  lib,
  buildGoModule,
  fetchFromGitHub,
  glib,
  makeBinaryWrapper,
  pkg-config,
  cairo,
  gdk-pixbuf,
  graphene,
  gtk4,
  libadwaita,
  pango,
  vulkan-headers,
  vulkan-loader,
  symlinkJoin,
  nix-update-script,
  gettext,
  kombucha,
  winetricks,
  buildFHSEnv,
}:

buildGoModule (finalAttrs: {
  pname = "vinegar";
  version = "1.9.4";

  __structuredAttrs = true;

  withKombucha = true;

  src = fetchFromGitHub {
    owner = "vinegarhq";
    repo = "vinegar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5RwRiHVOYxMBL92Z8H+0VxJtz6Y7yXpv70UqesLINCk=";
  };

  vendorHash = "sha256-kS8awIGI5xHY4i7hvKMLcZKdMiFaoirokd3TSpMbC8c=";

  nativeBuildInputs = [
    glib
    makeBinaryWrapper
    pkg-config
    gettext
  ];

  buildInputs = [
    cairo
    gdk-pixbuf
    glib.out
    graphene
    gtk4
    libadwaita
    pango.out
    vulkan-headers
    vulkan-loader
  ];

  postPatch = lib.optionalString finalAttrs.withKombucha ''
    substituteInPlace internal/config/config.go \
      --replace-fail 'cfg.Studio.WineRoot = dirs.WinePath' \
        'cfg.Studio.WineRoot = "${kombucha}"'
  '';

  buildPhase = ''
    runHook preBuild

    make PREFIX=$out

    runHook postBuild
  '';

  # We don't have buildGoDir and $exclude due to the Makefile skipping the default Go build phase
  checkPhase = ''
    runHook preCheck

    GOFLAGS=''${GOFLAGS//-trimpath/} go test ./...

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    make PREFIX=$out install

    runHook postInstall
  '';

  postInstall =
    let
      path = lib.makeBinPath [
        kombucha
        winetricks
      ];
    in
    ''
      wrapProgram $out/bin/vinegar \
        ${lib.optionalString finalAttrs.withKombucha "--prefix PATH : ${path}"} \
        --set-default PUREGOTK_LIB_FOLDER ${finalAttrs.passthru.libraryPath}/lib
    '';

  passthru = {
    libraryPath = symlinkJoin {
      name = "vinegar-puregotk-lib-folder";
      paths = [
        cairo
        gdk-pixbuf
        glib.out
        graphene
        gtk4
        libadwaita
        pango.out
        vulkan-loader
      ];
    };

    updateScript = nix-update-script { };

    # In the fhs version we let vinegar manage kombucha to keep upstream behavior
    fhs =
      let
        vinegar = finalAttrs.finalPackage.overrideAttrs {
          withKombucha = false;
        };
      in
      buildFHSEnv {
        inherit (vinegar) pname version meta;

        runScript = lib.getExe vinegar;

        targetPkgs =
          pkgs: with pkgs; [
            vinegar
            dbus
            fontconfig
            freetype
            gnutls
            libglvnd
            libpulseaudio
            libunwind
            libv4l
            SDL2
            udev
            vulkan-loader
            libx11
            libxcomposite
            libxcursor
            libxext
            libxi
            libxrandr
            libxrender
            libxkbcommon
            wayland
            xkeyboard-config
          ];
        extraInstallCommands = ''
          ln -s ${vinegar}/share $out/share
          ln -s ${vinegar}/lib $out/lib
        '';
      };
  };

  meta = {
    changelog = "https://github.com/vinegarhq/vinegar/releases/tag/v${finalAttrs.version}";
    description = "Open-source, minimal, configurable, fast bootstrapper for running Roblox Studio on Linux";
    homepage = "https://github.com/vinegarhq/vinegar";
    license = lib.licenses.gpl3Only;
    mainProgram = "vinegar";
    maintainers = with lib.maintainers; [
      HeitorAugustoLN
      jerryx77
    ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.fromSource ];
  };
})
