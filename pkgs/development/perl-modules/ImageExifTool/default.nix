{
  buildPerlPackage,
  fetchFromGitHub,
  gitUpdater,
  lib,
  versionCheckHook,
  ArchiveZip,
  CompressRawLzma,
  IOCompress,
  IOCompressBrotli,
}:

buildPerlPackage rec {
  pname = "Image-ExifTool";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "13.60";
=======
<<<<<<< HEAD
  version = "13.60";
=======
  version = "13.68";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "13.68";
=======
  version = "13.60";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "exiftool";
    repo = "exiftool";
    tag = version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-o2qO1pL+XFRC8Xvr1YKG29nFblhqZit1x0He5fv40zA=";
=======
<<<<<<< HEAD
    hash = "sha256-o2qO1pL+XFRC8Xvr1YKG29nFblhqZit1x0He5fv40zA=";
=======
    hash = "sha256-7p0L8QJQs2TiZOGU/F0nHqs+ATuyAiUug9Y7l8D3Whg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-7p0L8QJQs2TiZOGU/F0nHqs+ATuyAiUug9Y7l8D3Whg=";
=======
    hash = "sha256-o2qO1pL+XFRC8Xvr1YKG29nFblhqZit1x0He5fv40zA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    patchShebangs exiftool
  '';

  propagatedBuildInputs = [
    ArchiveZip
    CompressRawLzma
    IOCompress
    IOCompressBrotli
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-ver";

  passthru = {
    updateScript = gitUpdater { };
  };

  meta = {
    description = "Tool to read, write and edit EXIF meta information";
    longDescription = ''
      ExifTool is a platform-independent Perl library plus a command-line
      application for reading, writing and editing meta information in a wide
      variety of files. ExifTool supports many different metadata formats
      including EXIF, GPS, IPTC, XMP, JFIF, GeoTIFF, ICC Profile, Photoshop
      IRB, FlashPix, AFCP and ID3, as well as the maker notes of many digital
      cameras by Canon, Casio, DJI, FLIR, FujiFilm, GE, GoPro, HP,
      JVC/Victor, Kodak, Leaf, Minolta/Konica-Minolta, Motorola, Nikon,
      Nintendo, Olympus/Epson, Panasonic/Leica, Pentax/Asahi, Phase One,
      Reconyx, Ricoh, Samsung, Sanyo, Sigma/Foveon and Sony.
    '';
    homepage = "https://exiftool.org/";
    changelog = "https://exiftool.org/history.html";
    license =
      with lib.licenses;
      OR [
        gpl1Plus
        artistic2
      ];
    maintainers = with lib.maintainers; [
      anthonyroussel
    ];
    mainProgram = "exiftool";
  };
}
