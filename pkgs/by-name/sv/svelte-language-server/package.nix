{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_10,
  nodejs,
  makeBinaryWrapper,
  nix-update-script,
}:
let
  pnpm = pnpm_10;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "svelte-language-server";
  version = "0.19.3";

  src = fetchFromGitHub {
    owner = "sveltejs";
    repo = "language-tools";
    tag = "svelte-language-server@${finalAttrs.version}";
    hash = "sha256-DQ8vdf5EC0EEIkQ1cJIn4cNHfSeNjO7hez0K2yi5TDE=";
  };

  pnpmWorkspaces = [ "svelte-language-server..." ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    inherit pnpm;
    fetcherVersion = 3;
    hash = "sha256-ihAm9a7rdldpJiCo3LXS4nfKM+8v+MkF90PhlUozdbs=";
  };

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpm
    makeBinaryWrapper
  ];

  buildPhase = ''
    runHook preBuild

    pnpm run --filter=svelte-language-server... build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    # TsApiService imports the TypeScript 7 client at runtime, but it is a devDependency.
    cp -rL packages/language-server/node_modules/@typescript/native "$TMPDIR/native"
    rm -rf node_modules packages/*/node_modules

    pnpm install --filter=svelte-language-server... --prod --frozen-lockfile --offline \
      --force --ignore-scripts --config.public-hoist-pattern=svelte

    mkdir -p packages/language-server/node_modules/@typescript
    mv "$TMPDIR/native" packages/language-server/node_modules/@typescript/

    mkdir -p $out/lib/node_modules/svelte-language-server/
    mkdir -p $out/bin

    mv {packages,node_modules} $out/lib/node_modules/svelte-language-server/

    makeWrapper ${lib.getExe nodejs} $out/bin/svelteserver \
      --add-flags "$out/lib/node_modules/svelte-language-server/packages/language-server/bin/server.js" \
      --set NODE_PATH "$out/lib/node_modules/svelte-language-server/packages/language-server/node_modules/"

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    (
      cd "$out/lib/node_modules/svelte-language-server/packages/language-server"
      node -e "require('.'); require('@typescript/native/vscode')"
    )

    runHook postInstallCheck
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      "--version-regex"
      "svelte-language-server@(.*)"
    ];
  };

  meta = {
    description = "Language server (implementing the language server protocol) for Svelte";
    downloadPage = "https://www.npmjs.com/package/svelte-language-server";
    homepage = "https://github.com/sveltejs/language-tools";
    license = lib.licenses.mit;
    mainProgram = "svelteserver";
    maintainers = with lib.maintainers; [ dfjay ];
  };
})
