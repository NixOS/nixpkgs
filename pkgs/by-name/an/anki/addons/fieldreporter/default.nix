{
  lib,
  fetchFromGitHub,
  fetchpatch2,
  anki-utils,
  nix-update-script,
}:
anki-utils.buildAnkiAddon (finalAttrs: {
  pname = "fieldreporter";
  version = "0-unstable-2026-01-12";
  src = fetchFromGitHub {
    owner = "KamWithK";
    repo = "FieldReporter";
    rev = "10ebe8ccf6c20f8c41772f70dc9add2d33c54d4f";
    sha256 = "5/cEv5f50/TYc+AnR0c+dVoNZkFhPKAHSgeyYhOapwM=";
  };

  patches = [
    (fetchpatch2 {
      name = "some-fixes-from-fork"; # see https://github.com/KamWithK/FieldReporter/pull/6 . the original repo seems to be unmaintained
      url = "https://patch-diff.githubusercontent.com/raw/KamWithK/FieldReporter/pull/6.patch?full_index=1";
      sha256 = "nIDRoJ3C5XY/h/S5z3z7g/WP3bJzM1ubmSyeboWNDJE=";
    })
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Various commonly manually handled Anki language learning/mining related tasks automated (previously auto reorder)";
    longDescription = ''
      The default addon config will not work correctly! See https://github.com/L-M-Sherlock/FieldReporter/blob/master/config.md for config options
    '';
    homepage = "https://github.com/KamWithK/FieldReporter";
    license = lib.licenses.unfree; # no clear license
    maintainers = with lib.maintainers; [ proitheus ];
  };
})
