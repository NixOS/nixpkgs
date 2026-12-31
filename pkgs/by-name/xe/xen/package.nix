{
  lib,
  stdenv,
  testers,
  fetchFromGitHub,
  fetchpatch,
  replaceVars,

  # Xen
  acpica-tools,
  autoPatchelfHook,
  binutils-unwrapped-all-targets,
  bison,
  bzip2,
  cmake,
  dev86,
  e2fsprogs,
  flex,
  json_c,
  libnl,
  libuuid,
  lzo,
  ncurses,
  ocamlPackages,
  perl,
  pkg-config,
  python3Packages,
  systemd,
  xz,
  yajl,
  zlib,
  zstd,

  # Optional Components
  withFlask ? false,
  checkpolicy,
  withIPXE ? true,
  ipxe,
  withOVMF ? true,
  OVMF-xen,
  withSeaBIOS ? true,
  seabios-qemu,

  # Documentation
  pandoc,

  # Scripts
  bash,
  bridge-utils,
  coreutils,
  diffutils,
  drbd,
  gawk,
  gnugrep,
  gnused,
  inetutils,
  iproute2,
  iptables,
  kmod,
  multipath-tools,
  nbd,
  openiscsi,
  openvswitch,
  psmisc,
  util-linux,
  which,
}:

let
  inherit (lib)
    enableFeature
    genAttrs
    getExe
    getExe'
    optionalString
    optionals
    teams
    versionAtLeast
    versionOlder
    warn
    withFeature
    withFeatureAs
    ;
  inherit (lib.systems.inspect.patterns) isLinux isAarch64;
  inherit (lib.versions) majorMinor;
  inherit (lib.licenses)
    cc-by-40
    gpl2Only
    lgpl21Only
    mit
    ;

  # Xen has a ternary system for enabling and disabling optional firmwares.
  # - If we want a built-in firmware, then the correct flag to use is
  #   '--enable-X', or (withXenFeature true "X" null).
  # - If we want Xen to use a system firmware, then the correct to use is
  #   '--with-system-X=/path/to/firmware', or (withXenFeature true "X" drv).
  # - If we do not want Xen to use any firmware, then the correct flag to use is
  #   '--disable-X', or (withXenFeature false "X" null).
  withXenFeature =
    bool: key: value:
    if (bool && !isNull value) then
      (withFeatureAs bool "system-${key}" value)
    else
      (enableFeature bool key);

  # Mark versions older than minSupportedVersion as EOL.
  minSupportedVersion = "4.17";

  scriptDeps =
    let
      mkTools = pkg: tools: genAttrs tools (tool: getExe' pkg tool);
    in
    (genAttrs [
      "CONFIG_DIR"
      "CONFIG_LEAF_DIR"
      "LIBEXEC_BIN"
      "XEN_LOG_DIR"
      "XEN_RUN_DIR"
      "XEN_SCRIPT_DIR"
      "qemu_xen_systemd"
      "sbindir"
    ] (_: null))
    // (mkTools coreutils [
      "basename"
      "cat"
      "cp"
      "cut"
      "dirname"
      "head"
      "ls"
      "mkdir"
      "mktemp"
      "readlink"
      "rm"
      "seq"
      "sleep"
      "stat"
    ])
    // (mkTools drbd [
      "drbdadm"
      "drbdsetup"
    ])
    // (mkTools gnugrep [
      "egrep"
      "grep"
    ])
    // (mkTools iproute2 [
      "bridge"
      "ip"
      "tc"
    ])
    // (mkTools iptables [
      "arptables"
      "ip6tables"
      "iptables"
    ])
    // (mkTools kmod [
      "modinfo"
      "modprobe"
      "rmmod"
    ])
    // (mkTools libnl [
      "nl-qdisc-add"
      "nl-qdisc-delete"
      "nl-qdisc-list"
    ])
    // (mkTools util-linux [
      "flock"
      "logger"
      "losetup"
      "prlimit"
    ])
    // {
      awk = getExe' gawk "awk";
      brctl = getExe bridge-utils;
      diff = getExe' diffutils "diff";
      ifconfig = getExe' inetutils "ifconfig";
      iscsiadm = getExe' openiscsi "iscsiadm";
      killall = getExe' psmisc "killall";
      multipath = getExe' multipath-tools "multipath";
      nbd-client = getExe' nbd "nbd-client";
      ovs-vsctl = getExe' openvswitch "ovs-vsctl";
      sed = getExe gnused;
      systemd-notify = getExe' systemd "systemd-notify";
      which = getExe which;
    };
in

stdenv.mkDerivation (finalAttrs: {
  pname = "xen";
  version = "4.22.1";

  # This attribute can be overridden to correct the file paths in
  # `passthru` when building an unstable Xen.
  upstreamVersion = finalAttrs.version;
  # Useful for further identifying downstream Xen variants. (i.e. Qubes)
  vendor = "nixos";

  patches = [
    ./0001-makefile-efi-output-directory.patch

    (replaceVars ./0002-scripts-external-executable-calls.patch scriptDeps)

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa533.patch";
      hash = "sha256-c/2fZk+64uQYK6QzdOB4bXycsdr8nY48KGy3Hl5Bi+Q=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa534.patch";
      hash = "sha256-AeydVJQAPhKlEKtJGDzRbWMpinjZ3HqrW6FNecNKSJM=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa536.patch";
      hash = "sha256-h+C9KjvHAZi/NID0Bi9RwPsr6H8qISgCPZAcIEVXXVQ=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa537.patch";
      hash = "sha256-IcKpeMV3+hJ87YywwOdASpAuZPNYaiAFnjEINCH6y3Y=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa538.patch";
      hash = "sha256-kYLQTqJQudmLYi3bcOJv8vR7lD+t2DJtJzc5tYvoL2E=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa539.patch";
      hash = "sha256-axESW5qTOWcJONs18iSDU63Od+VCsa6xCDdJ/DWCuoE=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa540.patch";
      hash = "sha256-sX5p70yzOF8pIBVL+HgoREBxOF2v60xmEmsXa6kW1As=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa541.patch";
      hash = "sha256-Q5Id12Ctdf+MWxUdCwpvz3DTnRH8k6reWs3XkcVlPVI=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa548.patch";
      hash = "sha256-jXvra7isrkeIgyBLxOxw8CoDZuGzv90x8yfE5B88Cvk=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa549.patch";
      hash = "sha256-v5/sc0YYkvzMNHq6V8BSGlWkZEsD3w8hJPuNlW4yMpI=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa550.patch";
      hash = "sha256-r/MNk4RbQDs86pytTowJ0is0JgJztLz5E7g577WsPt4=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa551.patch";
      hash = "sha256-oBPu25Wmv3/Rvsh0tarX2Ukuauu8C2r/JefmR8Uf/tg=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa552/xsa552-4.22-1.patch";
      hash = "sha256-6UjqnbAc3s/MO7WShBpOHQ5N12zTW8jcdAHCC1HGlL0=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa552/xsa552-4.22-2.patch";
      hash = "sha256-zi4+t382n6im3D0frXCOO8+3GvvOCU7h9DCxFNm2TQQ=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa553.patch";
      hash = "sha256-0qq0x0ETuRJq2jxibZQSLjxDPCYQt2M+tEt1SehBJbk=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa542-4.22.patch";
      hash = "sha256-Qmwer2CHMlKe1SSFiyC48dpgBlhM0ViFkfWgtNITX5g=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa543.patch";
      hash = "sha256-MGnp48C+0sST7+QLBKmo7rNZBIKdzvYJdejStVtZGTc=";
    })
  ]
  ++ optionals (versionOlder finalAttrs.version "4.21") [
    # Patch `libxl` to search for `qemu-system-i386` properly.
    (fetchpatch {
      url = "https://github.com/xen-project/xen/commit/f6281291704aa356489f4bd927cc7348a920bd01.diff?full_index=1";
      hash = "sha256-LH+68kxH/gxdyh45kYCPxKwk+9cztLrScpC2pCNQV2M=";
    })
  ];

  outputs = [
    "out"
    "man"
    "doc"
    "dev"
    "boot"
    "ocaml"
  ];

  src = fetchFromGitHub {
    owner = "xen-project";
    repo = "xen";
    tag = "RELEASE-${finalAttrs.version}";
    hash = "sha256-ux5mDeCIelxrbkoo3bsUXuXjbpAvqTkC8djzrl8B828=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    acpica-tools
    autoPatchelfHook
    bison
    cmake
    dev86
    flex
    pandoc
    perl
    pkg-config
  ]
  ++ (with ocamlPackages; [
    findlib
    ocaml
    ocamlbuild
  ])
  ++ (with python3Packages; [
    python
    setuptools
    wrapPython
  ]);

  buildInputs = [
    bash
    bzip2
    e2fsprogs.dev
    libnl
    libuuid
    lzo
    ncurses
    xz
    yajl
    zlib
    zstd
  ]
  ++ optionals withFlask [ checkpolicy ]
  ++ optionals (versionOlder finalAttrs.version "4.19") [ systemd ]
  ++ optionals (versionAtLeast finalAttrs.version "4.21") [ json_c ];

  configureFlags = [
    (enableFeature true "systemd")
    (withFeature true "system-qemu")
    (withFeatureAs true "systemd-sleep" "$out/lib/systemd/system-sleep")
    (withXenFeature withSeaBIOS "seabios" seabios-qemu.firmware)
    (withXenFeature withOVMF "ovmf" OVMF-xen.mergedFirmware)
    (withXenFeature withIPXE "ipxe" ipxe.firmware)
    (enableFeature withFlask "xsmpolicy")
  ];

  makeFlags = [
    "SUBSYSTEMS=${toString finalAttrs.buildFlags}"

    "PREFIX=$(out)"
    "BASH_COMPLETION_DIR=$(PREFIX)/share/bash-completion/completions"

    "XEN_WHOAMI=${finalAttrs.pname}"
    "XEN_DOMAIN=${finalAttrs.vendor}"

    "GIT=${getExe' coreutils "false"}"
    "WGET=${getExe' coreutils "false"}"
    "EFI_VENDOR=${finalAttrs.vendor}"
    "INSTALL_EFI_STRIP=1"
    "LD=${getExe' binutils-unwrapped-all-targets "ld"}"
  ]
  # These flags set the CONFIG_* options in /boot/xen.config
  # and define if the default policy file is built. However,
  # the Flask binaries always get compiled by default.
  ++ optionals withFlask [
    "XSM_ENABLE=y"
    "FLASK_ENABLE=y"
  ];

  buildFlags = [
    "xen"
    "tools"
    "docs"
  ];

  enableParallelBuilding = true;

  dontUseCmakeConfigure = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out $out/share $boot
    cp -prvd dist/install/nix/store/*/* $out/
    cp -prvd dist/install/etc $out
  ''
  # Decompresses the multiboot binary so it's present for bootloaders such as Limine
  # The find command is used instead of a simple file glob so we skip processing symlinks
  + ''
    find dist/install/boot -type f -name '*.gz' -print -exec gunzip -k '{}' ';'
    cp -prvd dist/install/boot $boot
  ''
  # Copy the xsd_glue OCaml plugin interface to the ocaml output.
  # This allows other derivations (namely oxenstored) to depend on the
  # canonical plugin interface without pulling in the entire xen package,
  # and avoiding issues that arise when the plugin interface is built twice,
  # once in this package, and again in the oxenstored package, leading to
  # a mismatch in hash between the two interfaces and the plugin not being
  # able to load in oxenstored.
  + ''
    mkdir -p $ocaml/lib/ocaml
    if [ -d $out/lib/ocaml/*/site-lib/xsd_glue ]; then
      ocamlVersion=$(ls $out/lib/ocaml/)
      mkdir -p $ocaml/lib/ocaml/$ocamlVersion/site-lib
      cp -prvd $out/lib/ocaml/$ocamlVersion/site-lib/xsd_glue $ocaml/lib/ocaml/$ocamlVersion/site-lib/
    fi
  ''
  # Also provide the canonical plugin_interface_v1 source files so
  # downstream packages can build ABI-compatible OCaml modules against
  # the versions built in the xen derivation. The dependency on the Xen
  # package in this way also keeps the plugin, interface, oxenstored
  # and xen packages coupled.
  + ''
    mkdir -p $ocaml/share/xen/ocaml/xsd_glue
    cp -v tools/ocaml/libs/xsd_glue/plugin_interface_v1.ml $ocaml/share/xen/ocaml/xsd_glue/
    cp -v tools/ocaml/libs/xsd_glue/plugin_interface_v1.mli $ocaml/share/xen/ocaml/xsd_glue/

    runHook postInstall
  '';

  postInstall =
    # Wrap xencov_split, xenmon and xentrace_format.
    # We also need to wrap pygrub, which lies in $out/libexec/xen/bin.
    ''
      wrapPythonPrograms
      wrapPythonProgramsIn "$out/libexec/xen/bin" "$out ''${pythonPath[*]}"
    '';

  postFixup = ''
    addAutoPatchelfSearchPath $out/lib
    autoPatchelf $out/libexec/xen/bin
  ''
  # Flask is particularly hard to disable. Even after
  # setting the make flags to `n`, it still gets compiled.
  # If withFlask is disabled, delete the extra binaries.
  + optionalString (!withFlask) ''
    rm -f $out/bin/flask-*
  '';

  passthru = {
    efi = "boot/xen-${finalAttrs.upstreamVersion}.efi";
    multiboot = "boot/xen-${finalAttrs.upstreamVersion}";
    flaskPolicy =
      if withFlask then
        warn "This Xen was compiled with FLASK support, but the FLASK file may not match the Xen version number. Please hardcode the path to the FLASK file instead." "boot/xenpolicy-${finalAttrs.upstreamVersion}"
      else
        throw "This Xen was compiled without FLASK support.";
    # This test suite is very simple, as Xen's userspace
    # utilities require the hypervisor to be booted.
    tests = {
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage;
        moduleNames = [
          "xencall"
          "xencontrol"
          "xendevicemodel"
          "xenevtchn"
          "xenforeignmemory"
          "xengnttab"
          "xenguest"
          "xenhypfs"
          "xenlight"
          "xenmanage"
          "xenstat"
          "xenstore"
          "xentoolcore"
          "xentoollog"
          "xenvchan"
          "xlutil"
        ];
      };
    };
  };

  meta = {
    branch = majorMinor finalAttrs.version;

    description = "Type-1 hypervisor intended for embedded and hyperscale use cases";
    longDescription = ''
      The Xen Project Hypervisor is a virtualisation technology defined as a *type-1
      hypervisor*, which allows multiple virtual machines, known as domains, to run
      concurrently with the host on the physical machine. On a typical *type-2
      hypervisor*, the virtual machines run as applications on top of the
      host. NixOS runs as the privileged **Domain 0**, and can paravirtualise or fully
      virtualise **Unprivileged Domains**.

      Use with the `qemu_xen` package.
    ''
    + "\nIncludes:\n* `xen-${finalAttrs.upstreamVersion}.efi`: The Xen Project's [EFI binary](https://xenbits.xenproject.org/docs/${finalAttrs.meta.branch}-testing/misc/efi.html), available on the `boot` output of this package."
    + "\n* `xen-${finalAttrs.upstreamVersion}`: The Xen Project's multiboot binary, available on the `boot` output of this package."
    + optionalString withFlask "\n* `xsm-flask`: The [FLASK Xen Security Module](https://wiki.xenproject.org/wiki/Xen_Security_Modules_:_XSM-FLASK). The `xenpolicy` file is available on the `boot` output of this package."
    + optionalString withSeaBIOS "\n* `seabios`: Support for the SeaBIOS boot firmware on HVM domains."
    + optionalString withOVMF "\n* `ovmf`: Support for the OVMF UEFI boot firmware on HVM domains."
    + optionalString withIPXE "\n* `ipxe`: Support for the iPXE boot firmware on HVM domains.";

    homepage = "https://xenproject.org/";
    downloadPage = "https://downloads.xenproject.org/release/xen/${finalAttrs.version}/";
    changelog = "https://wiki.xenproject.org/wiki/Xen_Project_${finalAttrs.meta.branch}_Release_Notes";

    license = [
      # Documentation.
      cc-by-40
      # Most of Xen is licensed under the GPL v2.0.
      gpl2Only
      # Xen Libraries and the `xl` command-line utility.
      lgpl21Only
      # Development headers in $dev/include.
      mit
    ];

    teams = [ teams.xen ];
    knownVulnerabilities = optionals (versionOlder finalAttrs.version minSupportedVersion) [
      "The Xen Project Hypervisor version ${finalAttrs.version} is no longer supported by the Xen Project Security Team. See https://xenbits.xenproject.org/docs/unstable/support-matrix.html"
    ];

    mainProgram = "xl";

    platforms = [ isLinux ];
    badPlatforms = [ isAarch64 ];
  };
})
