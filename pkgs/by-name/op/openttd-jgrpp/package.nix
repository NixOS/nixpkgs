{
  lib,
  fetchFromGitHub,
  nix-update-script,
  openttd,
  zstd,
}:

openttd.overrideAttrs (
  finalAttrs: oldAttrs: {
    pname = "openttd-jgrpp";
    version = "0.74.0";

    src = fetchFromGitHub {
      owner = "JGRennison";
      repo = "OpenTTD-patches";
      tag = "jgrpp-${finalAttrs.version}";
      hash = "sha256-bkoxpndR6eUoKotKaPKXZ5BG4Xza2DtBF4NL5wmLxH0=";
    };

    # openttd's CMake 4.5 fix is already in this source
    patches = [ ];

    buildInputs = oldAttrs.buildInputs ++ [ zstd ];

    buildFlags = [
      "all"
      "openttd_test"
    ];

    passthru = oldAttrs.passthru // {
      updateScript = nix-update-script {
        extraArgs = [
          "--version-regex"
          "jgrpp-(.*)"
        ];
      };
    };

    meta = oldAttrs.meta // {
      description = "OpenTTD with JGR's patch pack";
      homepage = "https://github.com/JGRennison/OpenTTD-patches";
      changelog = "https://github.com/JGRennison/OpenTTD-patches/blob/${finalAttrs.src.tag}/jgrpp-changelog.md";
      maintainers = with lib.maintainers; [ artifycz ];
      downloadPage = "https://github.com/JGRennison/OpenTTD-patches/releases";
    };
  }
)
