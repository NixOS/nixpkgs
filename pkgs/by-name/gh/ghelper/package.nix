{
  lib,
  stdenv,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  addDriverRunpath,
  clang,
  coreutils,
  dbus,
  expat,
  fontconfig,
  freetype,
  glib,
  icu,
  libbpf,
  libglvnd,
  libice,
  libsm,
  libx11,
  libxcb,
  libxcursor,
  libxext,
  libxfixes,
  libxi,
  libxinerama,
  libxkbcommon,
  libxrandr,
  libxrender,
  nix-update-script,
  openssl,
  pipewire,
  pkg-config,
  runtimeShell,
  ryzenadj,
  wayland,
  wlr-randr,
  zlib,
}:

buildDotnetModule (finalAttrs: {
  pname = "ghelper";
  version = "1.0.103";

  src = fetchFromGitHub {
    owner = "utajum";
    repo = "g-helper-linux";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FD2Z56A6xSjlDGxfvSH4XXLtusOBCtz7MSZdDScayvo=";
  };

  projectFile = "src/GHelper.Linux.csproj";
  nugetDeps = ./deps.json;

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = null;

  runtimeId = "linux-x64";
  strictDeps = true;
  __structuredAttrs = true;
  selfContainedBuild = true;
  executables = [ "ghelper" ];
  dotnetFlags = [ "-p:Version=${finalAttrs.version}" ];

  nativeBuildInputs = [
    addDriverRunpath
    clang
    pkg-config
  ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    fontconfig
    icu
    openssl
    pipewire
    zlib
  ];

  runtimeDeps = [
    (lib.getLib stdenv.cc.cc)
    dbus
    expat
    fontconfig
    freetype
    glib
    icu
    libglvnd
    libice
    libsm
    libx11
    libxcb
    libxcursor
    libxext
    libxfixes
    libxi
    libxinerama
    libxkbcommon
    libxrandr
    libxrender
    openssl
    pipewire
    wayland
    zlib
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ ryzenadj ])
  ];

  preBuild = ''
    substituteInPlace install/90-ghelper.rules \
      --replace-fail "/bin/chmod" "${lib.getExe' coreutils "chmod"}" \
      --replace-fail "/bin/sh" "${runtimeShell}" \
      --replace-fail "VERSION_PLACEHOLDER" "${finalAttrs.version}"

    # Build PipeWire audio helper (rnnoise + DSP chain)
    make -C audio-helper -j"$NIX_BUILD_CORES"
    mkdir -p build/embedded
    cp audio-helper/ghelper-audio build/embedded/ghelper-audio

    # Use nixpkgs wlr-randr instead of compiling the vendored copy
    cp ${lib.getExe wlr-randr} vendor/wlr-randr/wlr-randr

    # Build privileged GPU helper with embedded eBPF filter
    (
      cd vendor/gpu-helper
      ${lib.getExe' clang.cc "clang"} -O2 -g -Wall -target bpf -D__TARGET_ARCH_x86 \
        -c bpf/ghelper_gpublock.bpf.c -o bpf/ghelper_gpublock.bpf.o
      {
        printf 'unsigned char gh_bpf_obj[] = {\n'
        od -An -tx1 -v bpf/ghelper_gpublock.bpf.o \
          | awk '{for(i=1;i<=NF;i++) printf "0x%s,", $i; print ""}'
        printf '};\nunsigned int gh_bpf_obj_len = %s;\n' \
          "$(stat -c%s bpf/ghelper_gpublock.bpf.o)"
      } > bpf_blob.h
      cc -O2 -Wall -Wno-unused-result -DNDEBUG -DGH_HAVE_BPF_BLOB \
        -o gpu-helper gpu-helper.c \
        process_ops.c nvidia_ops.c pci_ops.c wmi_ops.c ec_ops.c msr_ops.c \
        lenovo_ops.c bpf_ops.c lsm_ops.c \
        -ldl
    )
  '';

  postInstall = ''
    rm -f $out/lib/ghelper/ghelper.dbg

    # Place native SkiaSharp/HarfBuzzSharp libraries alongside the binary so
    # NativeLibExtractor loads them from the exe directory.
    for lib_spec in \
        "libSkiaSharp.so:skiasharp.nativeassets.linux" \
        "libHarfBuzzSharp.so:harfbuzzsharp.nativeassets.linux"; do
      lib_name="''${lib_spec%%:*}"
      pkg_name="''${lib_spec##*:}"
      so_path=$(find -L "$NUGET_PACKAGES" "$NUGET_FALLBACK_PACKAGES" \
                -path "*/$pkg_name/*/runtimes/linux-x64/native/$lib_name" 2>/dev/null \
                | sort -V | tail -1)
      if [ -z "$so_path" ]; then
        echo "ERROR: $lib_name not found in restored NuGet packages" >&2
        exit 1
      fi
      install -m755 "$so_path" "$out/lib/ghelper/$lib_name"
    done

    install -Dm755 vendor/gpu-helper/gpu-helper $out/bin/gpu-helper
    install -Dm755 install/gpu-block-helper.sh $out/bin/gpu-block-helper.sh
    install -Dm755 install/ghelper-gpu-boot.sh $out/bin/ghelper-gpu-boot.sh
    install -Dm644 install/90-ghelper.rules $out/lib/udev/rules.d/90-ghelper.rules
    install -Dm644 install/ghelper.desktop $out/share/applications/ghelper.desktop
    install -Dm644 install/ghelper.png $out/share/icons/hicolor/256x256/apps/ghelper.png
  '';

  postFixup = ''
    addDriverRunpath $out/bin/gpu-helper
    patchelf --add-rpath ${lib.makeLibraryPath [ libbpf ]} $out/bin/gpu-helper
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "ASUS/Lenovo laptop control utility for Linux";
    homepage = "https://github.com/utajum/g-helper-linux";
    changelog = "https://github.com/utajum/g-helper-linux/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ yeetologist ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "ghelper";
  };
})
