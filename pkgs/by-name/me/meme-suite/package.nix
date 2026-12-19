{
  lib,
  runCommand,
  stdenv,
  fetchurl,
  inetutils,
  libxml2,
  libxslt,
  nix-update-script,
  perlPackages,
  python3,
  writeShellScript,
  zlib,
}:

let
  # bin/xstreme and other wrappers are perl scripts that load these
  # modules at runtime, so the perl configure embeds must carry them
  perlWithPackages = perlPackages.perl.withPackages (
    p: with p; [
      FileWhich
      HTMLParser
      HTMLTemplate
      HTMLTree
      JSON
      XMLSimple
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "meme-suite";
  version = "5.5.9";

  src = fetchurl {
    url = "https://meme-suite.org/meme-software/${finalAttrs.version}/meme-${finalAttrs.version}.tar.gz";
    hash = "sha256-BAb7ex3Cf2qrPW06KezfYXu92UZpDPqXyiEpvCEL/RI=";
  };

  nativeBuildInputs = [
    perlWithPackages
    python3
  ];

  buildInputs = [
    libxml2
    libxslt
    zlib
  ];

  strictDeps = true;
  enableParallelBuilding = true;
  doCheck = true;
  # MEME's own suite runs mast, which aborts without a hostname binary
  nativeCheckInputs = [ inetutils ];

  xml2Config = writeShellScript "xml2-config" ''
    case "$1" in
      --version) echo "${libxml2.version}" ;;
      --cflags) echo "-I${libxml2.dev}/include/libxml2" ;;
      --libs) echo "-L${libxml2.out}/lib -lxml2" ;;
    esac
  '';

  xsltConfig = writeShellScript "xslt-config" ''
    case "$1" in
      --version) echo "${libxslt.version}" ;;
      --cflags) echo "-I${libxslt.dev}/include -I${libxml2.dev}/include/libxml2" ;;
      --libs) echo "-L${libxslt.out}/lib -lxslt -L${libxml2.out}/lib -lxml2" ;;
    esac
  '';

  # MEME only probes for xml2-config and xslt-config, which modern libxml2 and
  # libxslt no longer ship, so point it at the system copies by hand.
  configureFlags = [
    "XML2_CONFIG=${finalAttrs.xml2Config}"
    "XSLT_CONFIG=${finalAttrs.xsltConfig}"
  ];

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--url"
        "https://meme-suite.org/meme/doc/release-notes.html"
        "--version-regex"
        "MEME version ([0-9]+\\.[0-9]+\\.[0-9]+)"
      ];
    };

    tests =
      let
        sequences = builtins.toFile "meme-suite-test-sequences.fa" ''
          >seq1
          ACGTACGTTGGCCCAAAATTAAGGGCCCTTTACGTACGTTGGCCC
        '';
        motif = "${finalAttrs.finalPackage}/share/meme-${finalAttrs.version}/doc/examples/sample-dna-motif.meme";
      in
      {
        mast = runCommand "meme-suite-test-mast" { nativeBuildInputs = [ inetutils ]; } ''
          ${finalAttrs.finalPackage}/bin/mast ${motif} ${sequences} -oc $out >/dev/null
          grep -q "<mast" $out/mast.xml
        '';
        fimo = runCommand "meme-suite-test-fimo" { } ''
          ${finalAttrs.finalPackage}/bin/fimo --oc $out --thresh 1e-2 ${motif} ${sequences} >/dev/null
          grep -q "crp" $out/fimo.tsv
        '';
      };
  };

  meta = {
    description = "Motif-based sequence analysis tools";
    homepage = "https://meme-suite.org/meme/meme-software/";
    changelog = "https://meme-suite.org/meme/doc/release-notes.html";
    license = lib.licenses.unfree;
    maintainers = [ lib.maintainers.mimame ];
    mainProgram = "meme";
    platforms = lib.platforms.unix;
  };
})
