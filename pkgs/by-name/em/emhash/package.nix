{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "emhash";
  version = "1.4.1";

  src = fetchFromGitHub {
    owner = "ktprime";
    repo = "emhash";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HYZkdiFQJxm5Z5HNHQst4qJSRajlGZSxzgqvtjlluDQ=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
  ];

  cmakeFlags = [
    # By default, it will try to build various targets,
    # but we only care about the headers copied by the install target.
    "-DWITH_BENCHMARKS=Off"
    "-DWITH_EXAMPLES=Off"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/ktprime/emhash";
    changelog = "https://github.com/ktprime/emhash/releases/tag/v${finalAttrs.version}";
    description = "Fast and memory efficient c++ flat hash map/set";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kilyanni ];
    platforms = lib.platforms.all;
  };
})
