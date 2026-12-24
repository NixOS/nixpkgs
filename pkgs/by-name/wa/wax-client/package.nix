{
  fetchFromGitHub,
  fetchYarnDeps,
  lib,
  makeWrapper,
  nix-update-script,
  nodejs,
  stdenv,
  yarnBuildHook,
  yarnConfigHook,
  yarnInstallHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "wax-client";
  version = "0-unstable-2025-10-07";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Wax-Platform";
    repo = "Wax";
    rev = "e87966c0b3c629e3ae03ba3423f8cb8c4ce8a6d7";
    hash = "sha256-2gOv6S9TfzAZH5OloNtRo1jJFvfrrP8/i2zNX6hEq2U=";
  };

  sourceRoot = "${finalAttrs.src.name}/packages/client";

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${finalAttrs.src}/packages/client/yarn.lock";
    hash = "sha256-yvl8VrAHqPuiDEWO4KB6NKRhRzxkZhD/SvQVGzrX2fU=";
  };

  nativeBuildInputs = [
    yarnConfigHook
    yarnBuildHook
    yarnInstallHook
    nodejs
    makeWrapper
  ];

  env = {
    NODE_ENV = "production";
    # Matching https://github.com/Wax-Platform/Wax/blob/main/packages/client/Dockerfile-production
    CLIENT_PAGE_TITLE = "Wax";
    CLIENT_FAVICON_PATH = "../static/wax.ico";
    CLIENT_LANGUAGE = "en-US";
    CLIENT_FEATURE_UPLOAD_DOCX_FILES = "true";
    CLIENT_FEATURE_BOOK_STRUCTURE = "false";
  };

  yarnBuildScript = "coko-client-build";

  # Usage: `$out/lib/wax-client/_build` must be copied in a writable directory
  # then `$out/lib/wax-client/env.sh` called to generate `_build/env.js`
  # and then `_build/` must be served by a Web server.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/wax-client
    cp -r _build $out/lib/wax-client/
    cp node_modules/@coko/client/scripts/env.sh $out/lib/wax-client/

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    homepage = "https://github.com/Wax-Platform/Wax";
    description = "Wax Platform web client for collaborative document editing";
    license = lib.licenses.mit;
    teams = with lib.teams; [ ngi ];
    platforms = lib.platforms.all;
  };
})
