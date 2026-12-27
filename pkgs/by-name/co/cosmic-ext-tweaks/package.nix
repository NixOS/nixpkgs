# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: Lily Foster <lily@lily.flowers>
# Portions of this code are adapted from nixos-cosmic
# https://github.com/lilyinstarlight/nixos-cosmic
{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  libcosmicAppHook,
  just,
  aws-lc,
  openssl,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cosmic-ext-tweaks";
  version = "0.2.7";

  src = fetchFromGitHub {
    owner = "cosmic-ext-orbit";
    repo = "cosmic-ext-tweaks";
    tag = finalAttrs.version;
    hash = "sha256-YPXrPNAjkH0q/NeelUPPq+mc7bv63RCXfM5AYYUks64=";
  };

  cargoHash = "sha256-klGWxH4bKjFOwYVr15+aWHdw575dPwOObVTJUx725Es=";

  separateDebugInfo = true;
  __structuredAttrs = true;

  env.VERGEN_GIT_SHA = finalAttrs.src.tag;

  nativeBuildInputs = [
    libcosmicAppHook
    just
  ];

  buildInputs = [
    openssl
    aws-lc
  ];

  dontUseJustBuild = true;
  dontUseJustCheck = true;

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
    "--set"
    "bin-src"
    "target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/cosmic-ext-tweaks"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/cosmic-ext-orbit/cosmic-ext-tweaks/releases/tag/${finalAttrs.version}";
    description = "Tweaking tool for the COSMIC Desktop Environment";
    homepage = "https://github.com/cosmic-ext-orbit/cosmic-ext-tweaks";
    license = lib.licenses.gpl3Only;
    mainProgram = "cosmic-ext-tweaks";
    maintainers = with lib.maintainers; [ HeitorAugustoLN ];
    platforms = lib.platforms.linux;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
  };
})
