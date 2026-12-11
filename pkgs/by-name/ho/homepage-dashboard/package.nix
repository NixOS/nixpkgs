{
  fetchFromGitHub,
  node-gyp-build,
  makeBinaryWrapper,
  nodejs,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  python3,
  stdenv,
  unixtools,
  cctools,
  lib,
  nixosTests,
  enableLocalIcons ? false,
}:
let
  dashboardIcons = fetchFromGitHub {
    owner = "homarr-labs";
    repo = "dashboard-icons";
    rev = "f222c55843b888a82e9f2fe2697365841cbe6025"; # Until 2025-07-11
    hash = "sha256-VOWQh8ZadsqNInoXcRKYuXfWn5MK0qJpuYEWgM7Pny8=";
  };

  installLocalIcons = ''
    mkdir -p $out/share/homepage/public/icons
    cp -r --no-preserve=mode ${dashboardIcons}/png/. $out/share/homepage/public/icons
    cp -r --no-preserve=mode ${dashboardIcons}/svg/. $out/share/homepage/public/icons
    cp ${dashboardIcons}/LICENSE $out/share/homepage/public/icons/
  '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "homepage-dashboard";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.9.1";
=======
<<<<<<< HEAD
  version = "2.9.1";
=======
  version = "2.10.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.10.0";
=======
  version = "2.9.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "gethomepage";
    repo = "homepage";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-X2paP7G3QWNjm7Sml1k1LAmgPUkt+D5X9vx8Mg5Krt0=";
=======
<<<<<<< HEAD
    hash = "sha256-X2paP7G3QWNjm7Sml1k1LAmgPUkt+D5X9vx8Mg5Krt0=";
=======
    hash = "sha256-pezu9krkiHiOqU0eXft4y0eJAFoR1jYWOeZ6FbkNEHI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-pezu9krkiHiOqU0eXft4y0eJAFoR1jYWOeZ6FbkNEHI=";
=======
    hash = "sha256-X2paP7G3QWNjm7Sml1k1LAmgPUkt+D5X9vx8Mg5Krt0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    pnpm = pnpm_10;
    fetcherVersion = 3;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-IyfEPq5fDFTu8Fmg1nL6+Ap1I/ugiyxNGYNxgVdu9DQ=";
=======
<<<<<<< HEAD
    hash = "sha256-IyfEPq5fDFTu8Fmg1nL6+Ap1I/ugiyxNGYNxgVdu9DQ=";
=======
    hash = "sha256-HxBqjzHqBPO7ERr5F5s2iyPZkan0yHivERQd9KqYo1k=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-HxBqjzHqBPO7ERr5F5s2iyPZkan0yHivERQd9KqYo1k=";
=======
    hash = "sha256-IyfEPq5fDFTu8Fmg1nL6+Ap1I/ugiyxNGYNxgVdu9DQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    makeBinaryWrapper
    nodejs
    pnpmConfigHook
    pnpm_10
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ cctools ];

  buildInputs = [
    node-gyp-build
  ];

  env.PYTHON = "${python3}/bin/python";

  preBuild = ''
    # patch next.js file-system-cache to use NIXPKGS_HOMEPAGE_CACHE_DIR
    # related:
    # * https://github.com/NixOS/nixpkgs/issues/328621 ("homepage-dashboard: Failed to update prerender cache")
    # * https://github.com/NixOS/nixpkgs/pull/337902 ("nixos/homepage-dashboard: set an explicit cache dir")
    # * https://github.com/NixOS/nixpkgs/issues/458494 ("homepage-dashboard: Dashboard styles are destroyed after a server restart")

    # source file
    substituteInPlace node_modules/next/dist/server/lib/incremental-cache/file-system-cache.js \
      --replace-fail 'this.serverDistDir = ctx.serverDistDir;' \
                     'this.serverDistDir = require("path").join((process.env.NIXPKGS_HOMEPAGE_CACHE_DIR || "/var/cache/homepage-dashboard"), "homepage");'

    # bundled runtimes
    for bundle in node_modules/next/dist/compiled/next-server/*.runtime.prod.js; do
      substituteInPlace "$bundle" \
        --replace-fail 'this.serverDistDir=e.serverDistDir' \
                       'this.serverDistDir=(process.env.NIXPKGS_HOMEPAGE_CACHE_DIR||"/var/cache/homepage-dashboard")+"/homepage"'
    done
  '';

  buildPhase = ''
    runHook preBuild
    mkdir -p config
    pnpm build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,share}
    cp -r .next/standalone $out/share/homepage/
    cp -r public $out/share/homepage/public
    chmod +x $out/share/homepage/server.js

    mkdir -p $out/share/homepage/.next
    cp -r .next/static $out/share/homepage/.next/static

    makeWrapper "${lib.getExe nodejs}" $out/bin/homepage \
      --set-default PORT 3000 \
      --set-default HOMEPAGE_CONFIG_DIR /var/lib/homepage-dashboard \
      --set-default NIXPKGS_HOMEPAGE_CACHE_DIR /var/cache/homepage-dashboard \
      --add-flags "$out/share/homepage/server.js" \
      --prefix PATH : "${lib.makeBinPath [ unixtools.ping ]}"

    ${if enableLocalIcons then installLocalIcons else ""}

    runHook postInstall
  '';

  doDist = false;

  passthru = {
    tests = {
      inherit (nixosTests) homepage-dashboard;
    };
    updateScript = ./update.sh;
  };

  meta = {
    description = "Highly customisable dashboard with Docker and service API integrations";
    changelog = "https://github.com/gethomepage/homepage/releases/tag/v${finalAttrs.version}";
    mainProgram = "homepage";
    homepage = "https://gethomepage.dev";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ parthiv-krishna ];
    platforms = lib.platforms.all;
  };
})
