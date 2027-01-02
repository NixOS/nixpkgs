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
  desktop-file-utils,
  expat,
  fontconfig,
  freetype,
  glib,
  icu,
  kmod,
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
  pciutils,
  pipewire,
  pkg-config,
  runtimeShell,
  ryzenadj,
  systemd,
  testers,
  udevCheckHook,
  util-linux,
  wayland,
  which,
  wlr-randr,
  xdg-utils,
  xrandr,
  zlib,
}:

let
  runtimeLibs = [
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

  gpuHelperPath = lib.makeBinPath [
    coreutils
    kmod
    systemd
  ];
in
buildDotnetModule (finalAttrs: {
  pname = "ghelper";
  version = "1.0.103";

  src = fetchFromGitHub {
    owner = "utajum";
    repo = "g-helper-linux";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FD2Z56A6xSjlDGxfvSH4XXLtusOBCtz7MSZdDScayvo=";
  };

  patches = [
    # Nix-specific: treat /nix/store installs as Nix-managed on any Linux
    # distro (resolve Nix-provided helpers from PATH, write stable autostart
    # entries, disable the privileged self-installer, and check 70-ghelper.rules).
    ./nix-managed-install.patch
    # Nix-specific: disable in-app self-updates, beta channel toggle, and
    # startup update prompts for Nix-managed installations.
    ./disable-self-update.patch
    # Nix-specific: drop world-writable compat0666 rules and scope device-node
    # permissions to seated users (uaccess) and the input group (0660).
    ./harden-udev-rules.patch
    # Nix-specific: include Nix-provided tool paths and /run/current-system/sw/bin
    # in gpu-helper's hardened PATH so execvp finds kmod, systemd, and nvidia-smi.
    ./fix-gpu-helper-path.patch
  ];

  projectFile = "src/GHelper.Linux.csproj";
  testProjectFile = "tests/GHelper.Linux.Tests/GHelper.Linux.Tests.csproj";
  nugetDeps = ./deps.json;

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  # Native AOT self-contained build does not need a separate .NET runtime.
  dotnet-runtime = null;

  # Upstream csproj pins PublishAot=true and RuntimeIdentifier=linux-x64.
  runtimeId = "linux-x64";
  strictDeps = true;
  __structuredAttrs = true;
  selfContainedBuild = true;
  executables = [ "ghelper" ];

  nativeBuildInputs = [
    addDriverRunpath
    clang
    pkg-config
    udevCheckHook
  ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    fontconfig
    icu
    openssl
    pipewire
    zlib
  ];

  runtimeDeps = runtimeLibs;

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${
      lib.makeBinPath [
        ryzenadj
        which
        wlr-randr
      ]
    }:${placeholder "out"}/bin:${placeholder "out"}/libexec"
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath [
      pciutils
      xdg-utils
      xrandr
    ])
  ];

  postPatch = ''
    # Remove vendored prebuilt ryzenadj static binary so it is not embedded;
    # nixpkgs' ryzenadj is provided on PATH instead.
    rm vendor/ryzenadj/ryzenadj

    substituteInPlace install/90-ghelper.rules \
      --replace-fail "/bin/chmod" "${lib.getExe' coreutils "chmod"}" \
      --replace-fail "/bin/sh" "${runtimeShell}" \
      --replace-fail "VERSION_PLACEHOLDER" "${finalAttrs.version}"

    substituteInPlace install/gpu-block-helper.sh \
      --replace-fail "#!/bin/bash" "#!${runtimeShell}" \
      --replace-fail "PATH=/usr/sbin:/usr/bin:/sbin:/bin" \
        'PATH="${gpuHelperPath}:/run/current-system/sw/bin:/usr/sbin:/usr/bin:/sbin:/bin"' \
      --replace-fail "/bin/false" "${lib.getExe' coreutils "false"}"

    substituteInPlace install/ghelper-gpu-boot.sh \
      --replace-fail "#!/usr/bin/env bash" "#!${runtimeShell}" \
      --replace-fail '/usr/local/lib/ghelper/gpu-helper' '${placeholder "out"}/bin/gpu-helper' \
      --replace-fail "/bin/false" "${lib.getExe' coreutils "false"}"

    substituteInPlace src/Gpu/GpuBootFiles.cs \
      --replace-fail "/bin/false" "${lib.getExe' coreutils "false"}"

    # In the Nix sandbox /bin lacks bash and coreutils; keep logger absent while
    # providing bash + coreutils so test_45_logger_missing still tests missing logger.
    substituteInPlace install/tests/test-ghelper-gpu-boot.sh \
      --replace-fail 'PATH="/tmp/nopath:/bin"' \
        'PATH="/tmp/nopath:${builtins.dirOf runtimeShell}:${lib.makeBinPath [ coreutils ]}"'

    substituteInPlace install/tests/test-gpu-helper.sh \
      --replace-fail "command -v cc" 'command -v "$CC"' \
      --replace-fail "cc -O2" '"$CC" -O2'
  '';

  preBuild = ''
    # Build PipeWire audio helper (rnnoise + DSP chain); installed to $out/libexec
    # and resolved via PATH rather than embedded and extracted to ~/.cache.
    make -C audio-helper CC="$CC" STRIP=true -j"$NIX_BUILD_CORES"

    # Build privileged GPU helper with embedded eBPF filter.
    # Use unwrapped clang.cc for -target bpf so Nix cc-wrapper host flags
    # are not injected into BPF compilation.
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
      "$CC" -O2 -Wall -Wno-unused-result -DNDEBUG -DGH_HAVE_BPF_BLOB \
        -DGH_NIX_PATH="\"${gpuHelperPath}\"" \
        -o gpu-helper gpu-helper.c \
        process_ops.c nvidia_ops.c pci_ops.c wmi_ops.c ec_ops.c msr_ops.c \
        lenovo_ops.c bpf_ops.c lsm_ops.c \
        -ldl
    )

    # Patch gpu-helper RUNPATH before dotnet build embeds it into ghelper.
    addDriverRunpath vendor/gpu-helper/gpu-helper
    patchelf --add-rpath ${lib.makeLibraryPath [ libbpf ]} vendor/gpu-helper/gpu-helper
  '';

  nativeCheckInputs = [
    util-linux
  ];

  doCheck = true;

  # Upstream's C# test suite is a standalone console executable (not VSTest).
  # Run it under a non-PID-1 subshell because the Linux Nix sandbox runs the
  # builder shell as PID 1, and GpuBlock_AllowedTree_MatchesSelfAndAncestors
  # inspects its parent process (while IsAllowedTree stops walking at PID 1).
  checkPhase = ''
    runHook preCheck

    bash -c '
      LD_LIBRARY_PATH="$1" ./tests/GHelper.Linux.Tests/bin/Release/net10.0/linux-x64/ghelper-tests
      rc=$?
      exit "$rc"
    ' _ "${lib.makeLibraryPath runtimeLibs}"
    bash install/tests/test-ghelper-gpu-boot.sh
    bash install/tests/test-gpu-helper.sh

    runHook postCheck
  '';

  postInstall = ''
    rm -f $out/lib/ghelper/ghelper.dbg

    # Place native SkiaSharp/HarfBuzzSharp libraries alongside the binary so
    # NativeLibExtractor loads them from the exe directory instead of extracting
    # into ~/.cache.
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

    install -Dm755 audio-helper/ghelper-audio $out/libexec/ghelper-audio
    install -Dm755 vendor/gpu-helper/gpu-helper $out/bin/gpu-helper
    install -Dm755 install/gpu-block-helper.sh $out/bin/gpu-block-helper.sh
    install -Dm755 install/ghelper-gpu-boot.sh $out/bin/ghelper-gpu-boot.sh
    # Install before systemd's 73-seat-late.rules so TAG+="uaccess" applies on the same event.
    install -Dm644 install/90-ghelper.rules $out/lib/udev/rules.d/70-ghelper.rules
    install -Dm644 install/ghelper.desktop $out/share/applications/ghelper.desktop
    install -Dm644 install/ghelper.appdata.xml $out/share/metainfo/ghelper.appdata.xml
    install -Dm644 install/ghelper.png $out/share/icons/hicolor/256x256/apps/ghelper.png
  '';

  doInstallCheck = true;

  # Re-apply dlopen RUNPATH entries after fixupPhase's shrink-rpath.
  postFixup = ''
    addDriverRunpath $out/bin/gpu-helper
    patchelf --add-rpath ${lib.makeLibraryPath [ libbpf ]} $out/bin/gpu-helper
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests.desktop = testers.runCommand {
      name = "ghelper-desktop-validation";
      nativeBuildInputs = [ desktop-file-utils ];
      script = ''
        desktop-file-validate ${finalAttrs.finalPackage}/share/applications/ghelper.desktop
        touch "$out"
      '';
    };
  };

  meta = {
    description = "ASUS/Lenovo laptop control utility for Linux";
    homepage = "https://github.com/utajum/g-helper-linux";
    changelog = "https://github.com/utajum/g-helper-linux/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode
    ];
    maintainers = with lib.maintainers; [ yeetologist ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "ghelper";
  };
})
