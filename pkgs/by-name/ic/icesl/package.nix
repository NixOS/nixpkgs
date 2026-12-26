{
  stdenv,
  lib,
  fetchzip,
  libglut,
  libxmu,
  libxi,
  libx11,
  libice,
  libGLU,
  libGL,
  libsm,
  libxext,
  glibc,
  lua5_1,
  openssl,
  glfw,
  dialog,
  makeWrapper,
}:
let
  lua = lua5_1;
  lpath = lib.makeLibraryPath [
    libxmu
    libxi
    libx11
    libglut
    libice
    libGLU
    libGL
    libsm
    libxext
    glibc
    lua
    glfw
    openssl
    stdenv.cc.cc.lib
  ];
in
stdenv.mkDerivation {
  pname = "iceSL";
  version = "2.5.3";

  # icesl.loria.fr now redirects to icesl/icesl-builds, which only carries amd64
  # beta snapshots, so the 2.5.3 release is fetched from the Internet Archive.

  src =
    if stdenv.hostPlatform.system == "x86_64-linux" then
      fetchzip {
        url = "https://web.archive.org/web/20261006202836id_/https://icesl.loria.fr/assets/packages/linux/amd64/IceSL_amd64.zip";
        sha256 = "1rbg2gxf6p08d3jkfrnjm9mzfq4babcl52mcbp6df5lnqj54gg7l";
      }
    else if stdenv.hostPlatform.system == "i686-linux" then
      fetchzip {
        url = "https://web.archive.org/web/20261006202836id_/https://icesl.loria.fr/assets/packages/linux/i386/IceSL_i386.zip";
        sha256 = "01znrqalb9iwajly4iww99by5j56w21dk9pxk7ah8fzghlyn0kcz";
      }
    else
      throw "Unsupported architecture";

  nativeBuildInputs = [ makeWrapper ];
  installPhase = ''
    cp -r ./ $out
    rm $out/bin/liblua.so
    # nixpkgs luabind only provides a static library
    mkdir $out/oldbin $out/lib
    mv $out/bin/libluabind.so $out/lib/libluabind.so
    mv $out/bin/IceSL-slicer $out/oldbin/IceSL-slicer
    runHook postInstall
  '';

  postInstall = ''
    patchelf --set-rpath "${lpath}" $out/lib/libluabind.so
    patchelf --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" \
      --set-rpath "$out/lib:${lpath}" \
      $out/oldbin/IceSL-slicer
    makeWrapper $out/oldbin/IceSL-slicer $out/bin/icesl --prefix PATH : ${dialog}/bin
  '';

  meta = {
    description = "GPU-accelerated procedural modeler and slicer for 3D printing";
    homepage = "https://icesl.loria.fr/";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.inria-icesl;
    platforms = [
      "i686-linux"
      "x86_64-linux"
    ];
    maintainers = with lib.maintainers; [ mgttlinger ];
  };
}
