{
  fenics-ufl,
}:

fenics-ufl.overrideAttrs (oldAttrs: rec {
  version = "2026.2.1";

  src = oldAttrs.src.override {
    tag = version;
    hash = "sha256-ewtApx/dJ8K7fRE0+X+nz1twBE4qS+7cfhCOcEDe2LU=";
  };
})
