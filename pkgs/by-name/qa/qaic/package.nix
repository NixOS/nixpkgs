{
  lib,
  stdenv,
  fetchFromGitHub,
  haskell,
  writeText,
}:

let
  haskellPackages = haskell.packages.ghc9103;
  src = fetchFromGitHub {
    owner = "qualcomm";
    repo = "QAIC";
    rev = "a66a0019fb488abae955bbc9b3a9de3dc15962d0";
    hash = "sha256-L8XWR4mZaokiIFrpEXILvlFLjSYlZNszHjJBjYNbyw8=";
  };
in
haskellPackages.mkDerivation {
  pname = "qaic";
  version = "01.00.51";

  inherit src;

  sourceRoot = "${src.name}/src";

  strictDeps = true;
  __structuredAttrs = true;

  isLibrary = false;
  isExecutable = true;
  doHaddock = false;

  executableHaskellDepends = with haskellPackages; [
    array
    base
    binary
    bytestring
    containers
    directory
    filepath
    mtl
    parsec
    pretty
    process
    syb
    text
    transformers
  ];

  preBuild = ''
    cat ${writeText "qaic-version-info.hs" ''
      gitcommit :: String
      gitcommit = "${src.rev}"
      ghcVersion :: String
      ghcVersion = "${haskellPackages.ghc.version}"
      cabalVersion :: String
      cabalVersion = "cabal-install not used"
      platform :: String
      platform = "${stdenv.buildPlatform.system}"
    ''} >> Compiler/Version.hs

    ghc -dynamic -O2 -outputdir build/file2hs -o file2hs-tool file2hs/file2hs.hs
    for name in Stub Skel CStub Env Allocator Wstring Slim; do
      ./file2hs-tool "Language.SO.$name" source \
        < "Language/SO/$name.c" > "Language/SO/$name.hs"
    done
  '';

  postInstall = ''
    install -Dm644 ../LICENSE.txt $out/share/licenses/qaic/LICENSE.txt
    mkdir -p $out/share/qaic
    cp -r ../inc $out/share/qaic/idl
  '';

  description = "Qualcomm IDL compiler for FastRPC stubs and DSP skeletons";
  homepage = "https://github.com/qualcomm/QAIC";
  license = lib.licenses.bsd3Clear;
  mainProgram = "qaic";
  maintainers = with lib.maintainers; [ dmfrpro ];
  platforms = lib.platforms.unix;
}
