{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  aws-c-common,
  nix,
  aws-lc,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "aws-c-cal";
  # nixpkgs-update: no auto update
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "awslabs";
    repo = "aws-c-cal";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7oKJcvoMpHVsajVkBYkAypBn1IXsddylN9Sq9KDYLwM=";
  };

  nativeBuildInputs = [ cmake ];

  buildInputs = [ aws-c-common ];

  propagatedBuildInputs = [ aws-lc ]; # aws-c-cal-config has find_dependency(crypto).

  strictDeps = true;

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" stdenv.hostPlatform.hasSharedLibraries)
  ];

  postPatch = ''
    # Force consumers to look up aws-lc in config mode, lookup would fail otherwise
    substituteInPlace cmake/aws-c-cal-config.cmake \
      --replace-fail 'find_dependency(crypto)' 'find_dependency(crypto CONFIG)'
  '';

  passthru.tests = {
    inherit nix;
  };

  __structuredAttrs = true;

  meta = {
    description = "AWS Crypto Abstraction Layer";
    homepage = "https://github.com/awslabs/aws-c-cal";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
    maintainers = [ ];
  };
})
