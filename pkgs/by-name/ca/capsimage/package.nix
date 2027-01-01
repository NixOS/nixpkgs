{
  lib,
  stdenv,
  fetchzip,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "capsimage";
  version = "5.21";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchzip {
    url = "https://www.kryoflux.com/download/spsdeclib_${finalAttrs.version}_source.zip";
    hash = "sha256-AGwsngFV6TgsDVDf3RCz50P6cmWeyA5bkDEpqwsBvNs=";
  };

  # MSVC keyword that breaks programs including the headers with GCC
  postPatch = ''
    substituteInPlace LibIPF/Caps{Lib,FDC}.h --replace-fail "__cdecl " ""
  '';

  nativeBuildInputs = [ cmake ];

  postInstall = ''
    # included by CapsLibAll.h, but not installed by upstream
    install -Dm644 ../Core/CommonTypes.h -t $out/include/CAPSImage

    # has to be included in all copies
    install -Dm644 ../LICENCE.txt -t $out/share/licenses/capsimage
  ''
  # emulators look for the lowercase name, which upstream installs outside of lib
  + lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    mv $out/libcapsimage.so $out/lib
  '';

  meta = {
    description = "SPS Decoder Library for IPF and CT Raw floppy disk images";
    homepage = "https://www.kryoflux.com/?page=download";
    # only non-commercial use and distribution are allowed
    license = lib.licenses.unfreeRedistributable;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ iedame ];
  };
})
