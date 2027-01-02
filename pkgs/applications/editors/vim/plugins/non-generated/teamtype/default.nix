{
  vimUtils,
  teamtype,
}:
vimUtils.buildVimPlugin rec {
  inherit (teamtype)
    pname
    version
    src
    patches
    meta
    ;

  sourceRoot = "${src.name}/nvim-plugin";
  # Patches are relative to the repository root
  patchFlags = [ "-p2" ];
}
