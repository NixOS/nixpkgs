{
  lib,
  stdenv,
  fetchurl,
  writeText,
  zlib,
  rpmextract,
  patchelf,
  which,
}:

let
  p =
    if stdenv.hostPlatform.is64bit then
      {
        arch = "x86_64";
        gcclib = "${lib.getLib stdenv.cc.cc}/lib";
        sha256 = "sha256-qNqFVX9ICG5ta3GMlwkRlZRFIcFWaXq6v50E8USuVaw=";
      }
    else
      {
        arch = "i386";
        gcclib = "${lib.getLib stdenv.cc.cc}/lib";
        sha256 = "sha256-6fIim/JIYUVrr/CYlIvP4a52KoI+/56xAHWc4VffTk0=";
      };
in
stdenv.mkDerivation rec {

  pname = "yandex-disk";
  version = "0.1.6.1082";

  src = fetchurl {
    url = "https://repo.yandex.ru/yandex-disk/rpm/stable/${p.arch}/${pname}-${version}-1.fedora.${p.arch}.rpm";
    sha256 = p.sha256;
  };

  buildInputs = [
    zlib
    stdenv.cc.cc
  ];
  builder = writeText "builder.sh" ''
    mkdir -pv $out/bin
    mkdir -pv $out/share
    mkdir -pv $out/etc

    mkdir -pv unpacked
    cd unpacked
    ${rpmextract}/bin/rpmextract $src

    mkdir -p $out/share/bash-completion/completions
    cp -r -t $out/bin usr/bin/*
    cp -r -t $out/share usr/share/*
    cp -r -t $out/share/bash-completion/completions etc/bash_completion.d/*

    sed -i 's@have@${which}/bin/which >/dev/null 2>\&1@' \
      $out/share/bash-completion/completions/yandex-disk-completion.bash

    ${patchelf}/bin/patchelf \
      --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" \
      --set-rpath "${zlib.out}/lib:${p.gcclib}" \
      $out/bin/yandex-disk
  '';

  meta = {
    homepage = "https://help.yandex.com/disk/cli-clients.xml";
    description = "Free cloud file storage service";
    maintainers = [
    ];
    platforms = [
      "i686-linux"
      "x86_64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    longDescription = ''
      Yandex.Disk console client for Linux lets you manage files on Disk without
      using a window interface or programs that support WebDAV. The advantages
      of the console client compared to a WebDAV connection:
       * low system resource requirements;
       * faster file reading and writing speeds;
       * faster syncing with Disk's server;
       * no need to be constantly connected to work with files.
    '';
    mainProgram = "yandex-disk";
  };
}
