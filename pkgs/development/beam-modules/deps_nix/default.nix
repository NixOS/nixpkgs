{
  lib,
  fetchFromGitHub,
  fetchMixDeps,
  mixRelease,
  hex,
  gnutar,
  gzip,
}:

mixRelease (finalAttrs: {
  pname = "deps_nix";
  version = "3.3.0";

  src = fetchFromGitHub {
    owner = "code-supply";
    repo = "deps_nix";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nUwouyY8G6cbc1J5Ub6ARPKXlTcqxHRYkzR6slxuemw=";
  };

  mixFodDeps = fetchMixDeps {
    pname = "mix-deps-${finalAttrs.pname}";
    inherit (finalAttrs) src version;
    hash = "sha256-Jvzm/CslrWCEt/x89Va5IPb2S2GOaAXaCWKDvkOQEhc=";
  };

  escriptBinName = "deps_nix";

  postFixup = ''
    wrapProgram "$out/bin/deps_nix" \
      --suffix ERL_LIBS : ${hex}/lib/erlang/lib \
      --suffix PATH : ${
        lib.makeBinPath [
          gnutar
          gzip
        ]
      }
  '';

  meta = {
    description = "Convert Mix dependencies to Nix derivations";
    homepage = "https://github.com/code-supply/deps_nix";
    changelog = "https://github.com/code-supply/deps_nix/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "deps_nix";
    maintainers = [ lib.maintainers.adamcstephens ];
  };
})
