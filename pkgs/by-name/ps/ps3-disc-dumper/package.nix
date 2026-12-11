{
  lib,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildDotnetModule,
  fetchFromGitHub,
  zlib,
  openssl,
  dotnetCorePackages,
  nix-update-script,
}:

buildDotnetModule rec {
  pname = "ps3-disc-dumper";
  version = "4.5.2";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  fetchFromGitHub,
  buildDotnetModule,
  copyDesktopItems,
  dbus,
  dotnetCorePackages,
  libGL,
  libxkbcommon,
  makeDesktopItem,
  nix-update-script,
  wayland,
}:

buildDotnetModule (finalAttrs: {
  pname = "ps3-disc-dumper";
  version = "4.6.0";

  __structuredAttrs = true;
  strictDeps = true;
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  buildDotnetModule,
  fetchFromGitHub,
  zlib,
  openssl,
  dotnetCorePackages,
  nix-update-script,
}:

buildDotnetModule rec {
  pname = "ps3-disc-dumper";
  version = "4.5.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "13xforever";
    repo = "ps3-disc-dumper";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    tag = "v${version}";
    hash = "sha256-Lf/8Lk8T4qVfgOMXpa7uVm4bjm7sJHFHVty3xIwStOc=";
  };

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.sdk_10_0;
  dotnetRestoreFlags = [ "-p:Configuration=${buildType}" ];
  buildType = "Linux";
  projectFile = "UI.Avalonia/UI.Avalonia.csproj";
  nugetDeps = ./deps.json;

  runtimeDeps = [
    zlib
    openssl
  ];

<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    tag = "v${finalAttrs.version}";
    hash = "sha256-GAqZNecXgvW7N5sdS/PNH7R0qa4ufJUOplu79HLXIpg=";
  };

  nativeBuildInputs = [ copyDesktopItems ];

  doCheck = true;

  postInstall = ''
    install -Dm644 UI.Avalonia/Assets/icon.svg $out/share/icons/hicolor/scalable/apps/ps3-disc-dumper.svg
  '';

  buildType = "Linux";

  desktopItems = [
    (makeDesktopItem {
      name = "ps3-disc-dumper";
      categories = [ "Utility" ];
      comment = finalAttrs.meta.description;
      desktopName = "PS3 Disc Dumper";
      exec = "ps3-disc-dumper";
      icon = "ps3-disc-dumper";
    })
  ];

  # needs network
  disabledTests = [
    "Tests.IrdTests.DiscDecryptionKeyTest"
    "Tests.IrdTests.FileStructureParseTest"
  ];

  dotnet-runtime = dotnetCorePackages.runtime_11_0;
  dotnet-sdk = dotnetCorePackages.sdk_11_0;

  dotnetRestoreFlags = [ "-p:Configuration=Linux" ];

  nugetDeps = ./deps.json;
  projectFile = "UI.Avalonia/UI.Avalonia.csproj";

  # dlopen'd by Avalonia
  runtimeDeps = [
    dbus
    libGL
    libxkbcommon
    wayland
  ];

  testProjectFile = "Tests/Tests.csproj";

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    tag = "v${version}";
    hash = "sha256-Lf/8Lk8T4qVfgOMXpa7uVm4bjm7sJHFHVty3xIwStOc=";
  };

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.sdk_10_0;
  dotnetRestoreFlags = [ "-p:Configuration=${buildType}" ];
  buildType = "Linux";
  projectFile = "UI.Avalonia/UI.Avalonia.csproj";
  nugetDeps = ./deps.json;

  runtimeDeps = [
    zlib
    openssl
  ];

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v(\\d+\\.\\d+\\.\\d+)$"
    ];
  };

  meta = {
    description = "Handy utility to make decrypted PS3 disc dumps";
    homepage = "https://github.com/13xforever/ps3-disc-dumper";
<<<<<<< HEAD
<<<<<<< HEAD
    license = lib.licenses.mit;
    mainProgram = "ps3-disc-dumper";
=======
<<<<<<< HEAD
    license = lib.licenses.mit;
    mainProgram = "ps3-disc-dumper";
=======
    changelog = "https://github.com/13xforever/ps3-disc-dumper/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    changelog = "https://github.com/13xforever/ps3-disc-dumper/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
=======
    license = lib.licenses.mit;
    mainProgram = "ps3-disc-dumper";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    maintainers = with lib.maintainers; [
      evanjs
      gepbird
    ];
    platforms = [ "x86_64-linux" ];
<<<<<<< HEAD
<<<<<<< HEAD
  };
}
=======
<<<<<<< HEAD
  };
}
=======
    mainProgram = "ps3-disc-dumper";
  };
})
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    mainProgram = "ps3-disc-dumper";
  };
})
=======
  };
}
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
