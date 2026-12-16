{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  darwin,
  makeBinaryWrapper,
}:

let
  pname = "verifast";
  version = "26.10";
in
stdenv.mkDerivation (
  finalAttrs:
  let
    srcs = {
      x86_64-linux = fetchurl {
        url = "https://github.com/verifast/verifast/releases/download/${finalAttrs.version}/${pname}-${finalAttrs.version}-linux.tar.gz";
        hash = "sha256-WtKmWZdFf9WZaif5MQfvflLJDA0StjtuZ/esvHPpDv0=";
      };
      aarch64-darwin = fetchurl {
        url = "https://github.com/verifast/verifast/releases/download/${finalAttrs.version}/${pname}-${finalAttrs.version}-macos-aarch.tar.gz";
        hash = "sha256-ZVcPyhrKFMU3LE9eD/W15rYyUCHwEfhL2oUXVHcdgsM=";
      };
    };
  in
  {
    inherit pname version;

    src =
      srcs.${stdenv.hostPlatform.system} or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

    dontConfigure = true;
    dontStrip = true;

    nativeBuildInputs =
      lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook
      ++ lib.optionals stdenv.hostPlatform.isDarwin [
        darwin.sigtool
        makeBinaryWrapper
      ];

    buildInputs = lib.optional stdenv.hostPlatform.isLinux (lib.getLib stdenv.cc.cc);

    # vf-rust-mir-exporter needs the rustc of the nightly toolchain VeriFast is
    # built with
    autoPatchelfIgnoreMissingDeps = [ "librustc_driver-*.so" ];

    installPhase = ''
      mkdir -p $out/bin
      cp -R bin $out/libexec
    ''
    # The IDE needs GTK 2, which is being removed from Nixpkgs
    + (lib.optionalString stdenv.hostPlatform.isLinux ''
      rm $out/libexec/{vfide,cargo-vfide,libgtksourceview-2.0.so.0}
    '')
    + (lib.optionalString stdenv.hostPlatform.isDarwin ''
      cp -R lib $out/lib
      install_name_tool -change '@executable_path/../lib/libz3.dylib' $out/lib/libz3.dylib $out/libexec/verifast

      install_name_tool -change libz3.dylib $out/lib/libz3.dylib $out/libexec/vfide-core

      for f in $out/libexec/vfide-core $out/lib/*.dylib; do
          for old in `otool -L $f | fgrep homebrew | sed -E 's|^[[:space:]]+([^ ]+).*$|\1|g'`; do
              new=`echo $old | sed -E 's|/opt/homebrew/.+/lib/([^ ]+)|\1|'`
              install_name_tool -change $old $out/lib/$new $f
              codesign --force -s - $f
          done
      done
    '')
    + (lib.optionalString stdenv.hostPlatform.isLinux ''
      ln -s $out/libexec/verifast $out/bin/verifast
    '')
    # On darwin, VeriFast looks for its data files (headers, specs, VERSION)
    # next to the path it is started from, without resolving symlinks
    + (lib.optionalString stdenv.hostPlatform.isDarwin ''
      makeBinaryWrapper $out/libexec/verifast $out/bin/verifast
      makeBinaryWrapper $out/libexec/vfide $out/bin/vfide
    '');

    meta = {
      description = "Verification for C and Java programs via separation logic";
      homepage = "https://people.cs.kuleuven.be/~bart.jacobs/verifast/";
      sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
      license = lib.licenses.mit;
      platforms = builtins.attrNames srcs;
      maintainers = [ lib.maintainers.thoughtpolice ];
      mainProgram = "verifast";
    };
  }
)
