{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  fetchNpmDeps,
  makeWrapper,
  nodejs_26,
  npm-lockfile-fix,
}:

let
  # Common and the six frontends are separate npm projects that depend on each other by path, so each needs its own deps
  workspaces = {
    "packages/Common" = "sha256-eOSvmtZxmPc39LJfLnBNrQ5rrYHEowV2UR9XBlYRDBA=";
    "packages/App/FeatureSet/Accounts" = "sha256-ls+Y6V2kpSUCQvn8A7WVt4sFKx4puPnFVkBPWFFoFrA=";
    "packages/App/FeatureSet/AdminDashboard" = "sha256-qmn2HG0+VvC7A9s+otEXVJCg92on5/KQOPjVqU3PCp8=";
    "packages/App/FeatureSet/BrowserRecorder" = "sha256-uCBKC5UoERvFHA0TkSgvEuxT3ISZ1qe52GYXNjEfuEI=";
    "packages/App/FeatureSet/Dashboard" = "sha256-fLp38NVIWVBeKi60ng8DpQuu8tVe4G9MGfhJEllD6ns=";
    "packages/App/FeatureSet/PublicDashboard" = "sha256-gTduh2gb946u4+wZAIFaskYibE2oXUcbwRzWnBz5GSE=";
    "packages/App/FeatureSet/StatusPage" = "sha256-6FHeE5k4t+5aREwWu28ulmOhQ/JwxrUROB8hM0tMt4c=";
  };
in
buildNpmPackage (finalAttrs: {
  pname = "oneuptime-app";
  version = "18.7.6";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "OneUptime";
    repo = "oneuptime";
    tag = finalAttrs.version;
    hash = "sha256-gqjUg10qR8oEMPdtTlbCnl1nY56aNYto5l0kALdFWL8=";
  };

  sourceRoot = "${finalAttrs.src.name}/packages/App";

  nodejs = nodejs_26;

  npmDepsHash = "sha256-TyDSebrKiLOOrsooSqwvEABrgWBYuy8NCkfIO90u6Jc=";

  nativeBuildInputs = [ makeWrapper ];

  # unpackPhase only makes sourceRoot writable, and Common sits outside it.
  # ee/ is the Enterprise Edition (ee/LICENSE, not Apache-2.0); the frontend
  # build bundles it whenever it is on disk, so build like upstream's
  # community image: without it.
  postPatch = ''
    chmod -R u+w ../..
    rm -rf ../../ee
  '';

  preBuild = lib.concatLines (
    lib.mapAttrsToList (
      dir: hash:
      let
        deps = fetchNpmDeps {
          name = "oneuptime-${lib.toLower (baseNameOf dir)}-npm-deps-${finalAttrs.version}";
          src = "${finalAttrs.src}/${dir}";
          # Upstream ships some of these lockfiles without `resolved`/`integrity` on a chunk of their entries, which cannot be fetched
          nativeBuildInputs = [ npm-lockfile-fix ];
          preBuild = "npm-lockfile-fix package-lock.json";
          inherit hash;
        };
      in
      ''
        (
          cd ../../${dir}
          # npmConfigHook requires both lockfiles to be identical, so take the
          # repaired one back out of the fetched deps.
          cp ${deps}/package-lock.json package-lock.json
          export npmDeps=${deps}
          npmConfigHook
        )
      ''
    ) workspaces
  );

  npmBuildScript = "build-frontends:prod";

  # The Dashboard service worker bakes both into its cache key at build time,
  # falling back to md5(Date.now()), which would make $out unreproducible.
  env = {
    GIT_SHA = finalAttrs.version;
    APP_VERSION = finalAttrs.version;
    ONEUPTIME_EDITION = "community";
  };

  postBuild = ''
    # The same generator stamps a wall-clock timestamp nothing reads.
    sed -i 's/^ \* Generated at: .*/ * Generated at: (reproducible build)/' \
      FeatureSet/Dashboard/public/sw.js

    npm run build-docs-css
    node ../Common/Scripts/build-mermaid-browser.js
  '';

  installPhase = ''
    runHook preInstall

    install -d $out/lib/oneuptime
    cp -a ../Common $out/lib/oneuptime/Common
    cp -a . $out/lib/oneuptime/App

    # The App and Common resolve files against the Docker image's /usr/src layout.
    find $out/lib/oneuptime -type f \( -name '*.ts' -o -name '*.ejs' \) \
      -not -path '*/node_modules/*' -not -path '*/Tests/*' \
      -exec sed -i \
        -e "s#/usr/src/app#$out/lib/oneuptime/App#g" \
        -e "s#/usr/src#$out/lib/oneuptime#g" {} +

    # Served at /install/<name>; not executable so patchShebangs leaves them alone.
    (
      cd ../..
      cp -r --no-preserve=mode --parents \
        agents/{CephAgent,DatabaseAgent,DockerAgent,DockerSwarmAgent,HostAIAgent,OpenStackAgent,PodmanAgent,ProxmoxAgent,StorageArrayAgent,VMwareAgent,XcpNgAgent} \
        HelmChart/AirGap/install.sh \
        HelmChart/Public/diagnose.sh \
        HelmChart/Public/kubernetes-agent/troubleshoot.sh \
        packages/{CLI,Probe,Runner}/Install \
        $out/lib/oneuptime
    )

    makeWrapper ${lib.getExe nodejs_26} $out/bin/oneuptime-app \
      --chdir $out/lib/oneuptime/App \
      --add-flags "--no-node-snapshot --require ts-node/register $out/lib/oneuptime/App/Index.ts" \
      --set TS_NODE_TRANSPILE_ONLY 1 \
      --set APP_VERSION ${finalAttrs.version}

    makeWrapper ${lib.getExe nodejs_26} $out/bin/oneuptime-app-migrate \
      --chdir $out/lib/oneuptime/App \
      --add-flags "--no-node-snapshot --require ts-node/register $out/lib/oneuptime/App/Migrate.ts" \
      --set TS_NODE_TRANSPILE_ONLY 1 \
      --set APP_VERSION ${finalAttrs.version}

    runHook postInstall
  '';

  meta = {
    description = "OneUptime server, dashboard, and status pages";
    homepage = "https://github.com/OneUptime/oneuptime";
    changelog = "https://github.com/OneUptime/oneuptime/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kashw2 ];
    mainProgram = "oneuptime-app";
    platforms = lib.platforms.linux;
  };
})
