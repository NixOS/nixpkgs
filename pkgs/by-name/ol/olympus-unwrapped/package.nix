{
  lib,
  fetchFromGitHub,
  fetchzip,
  buildDotnetModule,
  dotnetCorePackages,
  luajitPackages,
  sqlite,
  libarchive,
  curl,
  love,
  xdg-utils,
}:
let
  lua_cpath =
    with luajitPackages;
    lib.concatMapStringsSep ";" getLuaCPath [
      lsqlite3
      lua-subprocess
      nfd
    ];

  phome = "$out/lib/olympus";
  # The following variables are to be updated by the update script.
<<<<<<< HEAD
<<<<<<< HEAD
  version = "26.12.01.03";
  buildId = "6031"; # IMPORTANT: This line is matched with regex in update.sh.
  rev = "5004e667c4a513073f0e3b3eb869f7664c57587f";
=======
<<<<<<< HEAD
  version = "26.12.01.03";
  buildId = "6031"; # IMPORTANT: This line is matched with regex in update.sh.
  rev = "5004e667c4a513073f0e3b3eb869f7664c57587f";
=======
  version = "26.12.14.03";
  buildId = "6084"; # IMPORTANT: This line is matched with regex in update.sh.
  rev = "9baa94339a95a50cbce55ba9ceb005b8d80b09c0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "26.12.14.03";
  buildId = "6084"; # IMPORTANT: This line is matched with regex in update.sh.
  rev = "9baa94339a95a50cbce55ba9ceb005b8d80b09c0";
=======
  version = "26.12.01.03";
  buildId = "6031"; # IMPORTANT: This line is matched with regex in update.sh.
  rev = "5004e667c4a513073f0e3b3eb869f7664c57587f";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  fullVersion = "${version}-nixos-${buildId}-${builtins.substring 0 5 rev}";
in
buildDotnetModule {
  pname = "olympus-unwrapped";
  inherit version;

  strictDeps = false;

  src = fetchFromGitHub {
    inherit rev;
    owner = "EverestAPI";
    repo = "Olympus";
    fetchSubmodules = true; # Required. See upstream's README.
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Y7SRk9eHdsprkDDjllvdfkeSLYjHBPmEk0VIpcbEb6E=";
=======
<<<<<<< HEAD
    hash = "sha256-Y7SRk9eHdsprkDDjllvdfkeSLYjHBPmEk0VIpcbEb6E=";
=======
    hash = "sha256-XhK94hc7HzAXStZ/u9xButcAAq+FpeytUL/8kxnmcjU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-XhK94hc7HzAXStZ/u9xButcAAq+FpeytUL/8kxnmcjU=";
=======
    hash = "sha256-Y7SRk9eHdsprkDDjllvdfkeSLYjHBPmEk0VIpcbEb6E=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    libarchive # To create the .love file (zip format).
  ];

  nugetDeps = ./deps.json;
  dotnet-sdk = dotnetCorePackages.sdk_8_0;
  projectFile = "sharp/Olympus.Sharp.csproj";
  executables = [ ];
  installPath = "${placeholder "out"}/lib/olympus/sharp";

  # See the steps that replace 'SECRET DEV VERSION' and update src/version.txt
  # in azure-pipelines.yml from upstream.
  preConfigure = ''
    substituteInPlace sharp/Program.cs \
      --replace-fail "SECRET DEV VERSION" "${fullVersion}"
    echo ${fullVersion} > src/version.txt
  '';

  # The script find-love is hacked to use love from nixpkgs.
  # It is used to launch Loenn from Olympus.
  # I assume --fused is so saves are properly made (https://love2d.org/wiki/love.filesystem).
  preInstall = ''
    mkdir -p ${phome}
    makeWrapper ${lib.getExe love} ${phome}/find-love \
      --add-flags "--fused"

    install -Dm755 suppress-output.sh ${phome}/suppress-output

    mkdir -p $out/bin
    makeWrapper ${phome}/find-love $out/bin/olympus \
      --prefix LUA_CPATH ";" "${lua_cpath}" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ curl ]}" \
      --suffix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --add-flags ${phome}/olympus.love \
      --set DOTNET_ROOT ${dotnetCorePackages.runtime_8_0}/share/dotnet

    bsdtar --format zip --strip-components 1 -cf ${phome}/olympus.love src
  '';

  postInstall = ''
    install -Dm644 lib-linux/olympus.desktop $out/share/applications/olympus.desktop
    install -Dm644 src/data/icon.png $out/share/icons/hicolor/128x128/apps/olympus.png
    install -Dm644 LICENSE $out/share/licenses/olympus/LICENSE
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Cross-platform GUI Everest installer and Celeste mod manager";
    homepage = "https://github.com/EverestAPI/Olympus";
    downloadPage = "https://everestapi.github.io/#olympus";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      ulysseszhan
      petingoso
    ];
    mainProgram = "olympus";
    platforms = lib.platforms.unix;
    badPlatforms = lib.platforms.aarch; # Celeste doesn't support aarch in the first place
  };
}
