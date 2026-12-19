{
  apprise,
  beamMinimal29Packages,
  esbuild,
  fetchFromGitHub,
  fetchYarnDeps,
  ffmpeg-headless,
  fixup-yarn-lock,
  lib,
  nix-update-script,
  nixosTests,
  nodejs,
  quickjs-ng,
  sqlite,
  tailwindcss_4,
  yarn,
  yt-dlp,
}:
let
  beamPackages = beamMinimal29Packages.overrideScope (final: _: { elixir = final.elixir_1_20; });
in
beamPackages.mixRelease rec {
  pname = "pinchflat-ngx";
  version = "2026.12.0";

  src = fetchFromGitHub {
    owner = "TheBadFella";
    repo = "Pinchflat-NGX";
    tag = version;
    hash = "sha256-OcQNw35wAURCZ0jds5rTHJUj/A3JI/5jSJu3T/0/d8U=";
  };

  # force compile exqlite using our version
  env = {
    EXQLITE_USE_SYSTEM = "1";
    EXQLITE_SYSTEM_CFLAGS = "-I${sqlite.dev}/include";
    EXQLITE_SYSTEM_LDFLAGS = "-L${sqlite.out}/lib -lsqlite3";
  };

  mixFodDeps = beamPackages.fetchMixDeps {
    pname = "mix-deps-${pname}";
    inherit src version;
    hash = "sha256-ZeOuHPP2DA73WzbhAgqE803cAuM9y2NcSu7VGGRuEKw=";
  };
  removeCookie = false;

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${src}/assets/yarn.lock";
    hash = "sha256-BOXmeQxbcPG7FUT9kgakHEnazW6F/vXX6z/OMwnG1zs=";
  };

  nativeBuildInputs = [
    fixup-yarn-lock
    yarn
  ];
  buildInputs = [ nodejs ];

  postPatch = ''
    substituteInPlace config/config.exs --replace-fail 'config :esbuild,' 'config :esbuild, path: "${lib.getExe esbuild}",'
    substituteInPlace config/config.exs --replace-fail 'config :tailwind,' 'config :tailwind, path: "${lib.getExe tailwindcss_4}",'
    substituteInPlace lib/pinchflat/downloading/quality_option_builder.ex \
      --replace-fail /opt/pinchflat-ngx/yt-dlp-app-plugins "$out/share/pinchflat-ngx/yt-dlp-app-plugins"
    substituteInPlace lib/pinchflat/yt_dlp/command_runner.ex \
      --replace-fail /usr/local/bin/qjs "${lib.getExe quickjs-ng}"
  '';

  postBuild = ''
    export HOME=$PWD
    fixup-yarn-lock ~/assets/yarn.lock
    yarn --cwd assets config --offline set yarn-offline-mirror $yarnOfflineCache
    yarn --cwd assets install --offline --frozen-lockfile --ignore-engines --ignore-scripts --no-progress
    patchShebangs ~/assets/node_modules

    mix do deps.loadpaths --no-deps-check, tailwind default --minify + esbuild default --minify + phx.digest
  '';
  postInstall = ''
    mkdir -p "$out/share/pinchflat-ngx"
    cp -R docker/yt-dlp-app-plugins "$out/share/pinchflat-ngx/"
    wrapProgram $out/bin/pinchflat --prefix PATH : ${
      lib.makeBinPath [
        apprise
        ffmpeg-headless
        yt-dlp
      ]
    }
  '';

  passthru = {
    tests.nixos = nixosTests.pinchflat;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Enhanced, self-hosted YouTube media manager built on Pinchflat with Material 3 AMOLED UI, PostgreSQL support, OIDC SSO, and disk staging";
    homepage = "https://github.com/TheBadFella/Pinchflat-NGX";
    changelog = "https://github.com/TheBadFella/Pinchflat-NGX/releases/tag/${version}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      adamcstephens
      charludo
    ];
    platforms = beamPackages.erlang.meta.platforms;
    mainProgram = "pinchflat";
  };
}
