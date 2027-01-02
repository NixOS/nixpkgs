{
  lib,
  stdenv,
  cacert,
  cmake,
  dsp56300,
  fetchFromGitHub,
  git,
  glib,
  glslang,
  libepoxy,
  libpcap,
  libsamplerate,
  libslirp,
  meson,
  mkLibretroCore,
  ninja,
  perl,
  pixman,
  pkg-config,
  python3Packages,
  tomlplusplus,
  unstableGitUpdater,
  vulkan-headers,
  vulkan-loader,
  which,
  xxhash,
}:
mkLibretroCore {
  core = "xemu";
  version = "0-unstable-2026-12-23";

  src = fetchFromGitHub {
    owner = "WizzardSK";
    repo = "xemu-libretro";
    rev = "ba39f0c272d970ffe3b82b47f65e2673fca9cd1f";
    hash = "sha256-D/AjJmsg0rfP0dE2t5g+mSbXRsCqhhuBGbFS77gAz5g=";

    nativeBuildInputs = [
      git
      meson
    ];
    # Also fetch the Meson subprojects. It reports the ones without a meson.build as failed
    postFetch = ''
      cd "$out"
      export NIX_SSL_CERT_FILE=${cacert}/etc/ssl/certs/ca-bundle.crt

      meson subprojects download \
        SPIRV-Reflect VulkanMemoryAllocator berkeley-softfloat-3 berkeley-testfloat-3 genconfig \
        keycodemapdb libchdr nlohmann_json nv2a_vsh_cpu volk || true
      find subprojects -type d -name .git -prune -execdir rm -r {} +
    '';
  };

  extraNativeBuildInputs = [
    cmake
    meson
    ninja
    perl
    pkg-config
    python3Packages.distlib
    python3Packages.python
    python3Packages.pyyaml
    which
  ];

  extraBuildInputs = [
    dsp56300
    glib
    glslang
    libepoxy
    libsamplerate
    libslirp
    pixman
    tomlplusplus
    vulkan-headers
    vulkan-loader
    xxhash
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ libpcap ];

  postPatch = ''
    patchShebangs scripts

    # Upstream takes these headers from Homebrew
    substituteInPlace meson.build \
      --replace-fail "brew.found()" "true" \
      --replace-fail "run_command(brew, '--prefix', 'vulkan-headers'" "run_command('echo', '${vulkan-headers}'"

    # Use the shared glslang, as the standalone emulator does
    substituteInPlace meson.build \
      --replace-fail "if get_option('libretro') and host_os != 'android' and host_os != 'darwin'" "if false"

    substituteInPlace scripts/xemu-version.py \
      --replace-fail "datetime.utcnow()" "datetime.utcfromtimestamp($SOURCE_DATE_EPOCH)"

    # These game patches have no license. Users can still add them to system/xemu/patches
    for table in \
      ui/libretro-bundled-patches.h:LibretroBundledPatch:libretro_bundled_patches \
      ui/libretro-jay-patches.h:LibretroJayPatch:libretro_jay_patches; do
      IFS=: read -r file type name <<< "$table"
      sed -i "/^static const unsigned char/,\$d" "$file"
      echo "static const $type $name[] = { };" >> "$file"
    done
  '';

  dontUseCmakeConfigure = true;
  dontUseMesonConfigure = true;
  dontUseNinjaBuild = true;

  configureFlags = [
    "--target-list=i386-softmmu"
    "--disable-strip"
    "--disable-werror"
    "--extra-cflags=-DXBOX=1"
    "-Dlibretro=true"
    "-Db_staticpic=true"
    "-Dpipewire=disabled"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "--disable-cocoa"
    "--extra-cflags=-Wno-error=incompatible-pointer-types" # size_t is not VkDeviceSize there
  ];

  makefile = "Makefile";
  preBuild = "cd build";
  buildFlags = [ "xemu_libretro${stdenv.hostPlatform.extensions.sharedLibrary}" ];

  passthru.updateScript = unstableGitUpdater {
    branch = "libretro";
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "Port of xemu, the original Xbox emulator, to libretro";
    homepage = "https://github.com/WizzardSK/xemu-libretro";
    license = with lib.licenses; [
      gpl2Plus
      gpl3Plus # hakuX game patches
      mit # xemu-dashboard hard disk image
    ];
  };
}
