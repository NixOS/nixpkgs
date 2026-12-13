{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  boost,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dealii";
  version = "9.8.0";

  src = fetchFromGitHub {
    owner = "dealii";
    repo = "dealii";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TivjhIy2IVcyQqS42d7Tnp2pFnrD0UWa9RLgRHUnIFc=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ cmake ];

  buildInputs = [ boost ];

  meta = {
    homepage = "https://dealii.org/";
    description = "C++ software library supporting the creation of finite element codes";
    longDescription = ''
      deal.II is a C++ program library targeted at the computational solution of
      partial differential equations using adaptive finite elements.
      It uses state-of-the-art programming techniques to offer you a modern interface
      to the complex data structures and algorithms required.
    '';
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ neural-blade ];
    platforms = lib.platforms.unix;
  };
})
