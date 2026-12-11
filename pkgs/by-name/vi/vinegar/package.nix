{
  lib,
  buildGoModule,
  wine64Packages,
  fetchFromGitHub,
  glib,
  makeBinaryWrapper,
  pkg-config,
  cairo,
  gdk-pixbuf,
  graphene,
  gtk4,
  libadwaita,
  libGL,
  libxkbcommon,
  pango,
  vulkan-headers,
  vulkan-loader,
  wayland,
  winetricks,
  libxfixes,
  libxcursor,
  libx11,
  symlinkJoin,
  nix-update-script,
  gettext,
  fetchurl,
}:
let
  # Based on wine 11.22
  kombuchaPatches = fetchFromGitHub {
    name = "kombucha";
    owner = "vinegarhq";
    repo = "kombucha";
<<<<<<< HEAD
<<<<<<< HEAD
    tag = "20261129140919";
    hash = "sha256-WviCKN1Ky5ycBXUS4lKGC2O3y2vVH0vifbDIqJwoORY=";
=======
<<<<<<< HEAD
    tag = "20261129140919";
    hash = "sha256-WviCKN1Ky5ycBXUS4lKGC2O3y2vVH0vifbDIqJwoORY=";
=======
    tag = "20261213220021";
    hash = "sha256-jO62tbmR9p+3wJK7/Tbtnx5/Px/cn0u9Tf9hgjM9jDQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    tag = "20261213220021";
    hash = "sha256-jO62tbmR9p+3wJK7/Tbtnx5/Px/cn0u9Tf9hgjM9jDQ=";
=======
    tag = "20261129140919";
    hash = "sha256-WviCKN1Ky5ycBXUS4lKGC2O3y2vVH0vifbDIqJwoORY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    meta.license = lib.licenses.lgpl21Only;
  };

  wineVersion = "11.22";

  wine =
    (wine64Packages.unstable.override {
      dbusSupport = true;
      embedInstallers = true;
      pulseaudioSupport = true;
      x11Support = true;
      waylandSupport = true;
      alsaSupport = false;
    }).overrideAttrs
      (oldAttrs: {
        # Match upstream wine release for this kombucha release.
        # Upstream devs downgraded wine 11.23 to 11.22 due to "a regression that would need further investigation"
        # https://github.com/vinegarhq/kombucha/commit/7e443243989571011fe1937458a843b33429f978
        version = wineVersion;
        src = fetchurl {
          url = "https://dl.winehq.org/wine/source/11.x/wine-${wineVersion}.tar.xz";
          hash = "sha256-8XLpwb5z6GIFferh8OA86VkZmGxd+KGOHAgpw0hjye4=";
        };

        # https://github.com/vinegarhq/kombucha/blob/20261129140919/.github/workflows/build.yml
        configureFlags =
          lib.remove "--enable-win64" (oldAttrs.configureFlags or [ ])
          ++ import ./kombucha-configure-flags.nix;
        patches =
          oldAttrs.patches or [ ]
          ++ map (name: "${kombuchaPatches}/patches/${name}") [
            "0001-winex11.drv-Move-Xfixes-extension-query-to-process_a.patch"
            "0002-winex11-Use-XFixes-to-hide-cursor-before-warping-it.patch"
            "0003-explorer-Enable-virtual-desktop-shell-by-default.patch"
            "0004-ntdll-Add-kombucha_hacks.patch"
            "0005-ntdll-HACK-Search-for-ucrtbase-using-common-rules.patch"
            "0006-ntdll-Keep-more-LFH-block-groups-alive.patch"
            "0007-ntdll-Use-default-loadorder-for-DXVK-DLLs.patch"
            "0008-server-wineboot-Remove-syswow64-support-and-unnecess.patch"
            "0009-win32u-Don-t-load-bitmap-only-TTF-fonts-without-bitm.patch"
            "0010-wine.inf-Add-KombuchaOverrides.patch"
            "0011-wineboot-Add-WINEBOOT_HIDE_DIALOG-environment-variab.patch"
            "0012-winex11-Raise-hidden-windows-above-siblings-in-virtu.patch"
            "0013-winex11.drv-Use-the-Win32-move-loop-under-Xwayland.patch"
            "0014-winex11.drv-Don-t-let-the-WM-override-a-withdrawn-de.patch"
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
            "0015-winex11.drv-Lock-the-cursor-under-Xwayland-when-it-s.patch"
            "0016-wined3d-Detach-GL-contexts-from-destroyed-swapchains.patch"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
            "0015-winex11.drv-Lock-the-cursor-under-Xwayland-when-it-s.patch"
            "0016-wined3d-Detach-GL-contexts-from-destroyed-swapchains.patch"
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
          ];
      });
in
buildGoModule (finalAttrs: {
  pname = "vinegar";
  version = "1.9.4";

  __structuredAttrs = true;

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
    libGL
    libxkbcommon
    pango.out
    vulkan-headers
    vulkan-loader
    wayland
    wine
    winetricks
    libx11
    libxcursor
    libxfixes
  ];

  postPatch = ''
<<<<<<< HEAD
<<<<<<< HEAD
    substituteInPlace Makefile --replace-fail 'gtk-update-icon-cache' '${lib.getExe' gtk4 "gtk4-update-icon-cache"}'
=======
<<<<<<< HEAD
    substituteInPlace Makefile --replace-fail 'gtk-update-icon-cache' '${lib.getExe' gtk4 "gtk4-update-icon-cache"}'
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    substituteInPlace Makefile --replace-fail 'gtk-update-icon-cache' '${lib.getExe' gtk4 "gtk4-update-icon-cache"}'
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    substituteInPlace internal/config/config.go \
      --replace-fail 'cfg.Studio.WineRoot = dirs.WinePath' 'cfg.Studio.WineRoot = "${wine}"'
  '';

  buildPhase = ''
    runHook preBuild

    make PREFIX=$out

    runHook postBuild
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # Add getGoDirs to checkPhase since it is not being provided by the buildPhase
  preCheck = ''
    getGoDirs() {
      local type;
      type="$1"
      if [ -n "$subPackages" ]; then
        echo "$subPackages" | sed "s,\(^\| \),\1./,g"
      else
        find . -type f -name \*$type.go -exec dirname {} \; | grep -v "/vendor/" | sort --unique | grep -v "$exclude"
      fi
    }
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # We don't have buildGoDir and $exclude due to the Makefile skipping the default Go build phase
  checkPhase = ''
    runHook preCheck

    GOFLAGS=''${GOFLAGS//-trimpath/} go test ./...

    runHook postCheck
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  # Add getGoDirs to checkPhase since it is not being provided by the buildPhase
  preCheck = ''
    getGoDirs() {
      local type;
      type="$1"
      if [ -n "$subPackages" ]; then
        echo "$subPackages" | sed "s,\(^\| \),\1./,g"
      else
        find . -type f -name \*$type.go -exec dirname {} \; | grep -v "/vendor/" | sort --unique | grep -v "$exclude"
      fi
    }
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  installPhase = ''
    runHook preInstall

    make PREFIX=$out install

    runHook postInstall
  '';

  postInstall = ''
    wrapProgram $out/bin/vinegar \
      --prefix PATH : ${
        lib.makeBinPath [
          wine
          winetricks
        ]
      } \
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
