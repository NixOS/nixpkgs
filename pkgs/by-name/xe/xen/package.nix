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
<<<<<<< HEAD
<<<<<<< HEAD
  bridge-utils,
=======
<<<<<<< HEAD
  bridge-utils,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  bridge-utils,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
      brctl = getExe bridge-utils;
=======
<<<<<<< HEAD
      brctl = getExe bridge-utils;
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      brctl = getExe bridge-utils;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.22.0";
=======
<<<<<<< HEAD
  version = "4.22.0";
=======
  version = "4.22.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.22.1";
=======
  version = "4.22.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # This attribute can be overridden to correct the file paths in
  # `passthru` when building an unstable Xen.
  upstreamVersion = finalAttrs.version;
  # Useful for further identifying downstream Xen variants. (i.e. Qubes)
  vendor = "nixos";

  patches = [
    ./0001-makefile-efi-output-directory.patch

    (replaceVars ./0002-scripts-external-executable-calls.patch scriptDeps)

    (fetchpatch {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      url = "https://xenbits.xenproject.org/xsa/xsa509.patch";
      hash = "sha256-Ive95ewRsPe/Oq2NpqkcgXwKAi8pKJAF4eGQ9IkgM9A=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa510.patch";
      hash = "sha256-RxCN2TMqeXVjHZhqxLvhWE40vUkD52RDYNyd9+6K9mA=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa511.patch";
      hash = "sha256-y7TVcoXpeJoXnMOk1ESWyW53JbBTf8urrNYpwtmft/A=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa512-1.patch";
      hash = "sha256-Xky7ddRSd1d+Y/voEmsyiyMsU7NX/WM2/yOviaLv5gU=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa512-2.patch";
      hash = "sha256-4LgqC1F22kFjiVWgiSb1hZazbBF2Fziiif0Scv+ynho=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa514.patch";
      hash = "sha256-Ez4IaQbsb27nmyfbrdUeuqaCLJY5YfkYS2Mh+Crlf2Q=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa515.patch";
      hash = "sha256-p4/eNfnR/KL1QZ+6Ml4eWyMibXr1DEcBzhQ6XrKVVhM=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa516.patch";
      hash = "sha256-k+3i0akBvIDz6EnEaas+tzzVFAD9/SAOpjBFA6WnDcA=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa517.patch";
      hash = "sha256-3IyzQwK3+rM0BulhaAUBQCceLp/AuiXZSKMHaCkeMy8=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa518.patch";
      hash = "sha256-/JGtNoreyCo7SNDVxCB9RuvpZLbWzJj8djcKp2jsEqE=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa519-1.patch";
      hash = "sha256-vQAUDNcfSm4fKqdNGnfJzURSEji33lWAFXmZ4Q8ByMc=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa519-2.patch";
      hash = "sha256-dycKGN8YptATwc2bF/q+GOx3pGm/GXIv5On0BJnUgDc=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa520.patch";
      hash = "sha256-E2m+OOm7slNFV8t6Yhvbfn7FtBRE63GkCXMImQkDpnc=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa523-1.patch";
      hash = "sha256-/qCwbfdTPceZHReFDgLTuj5maaMk+N3gv/gADnv34ag=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa523-2.patch";
      hash = "sha256-3b93RK4inVHFTVZjc5f1KSIbxpiPJah3MQ93wXSeVsM=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
      url = "https://xenbits.xenproject.org/xsa/xsa542-4.22.patch";
      hash = "sha256-Qmwer2CHMlKe1SSFiyC48dpgBlhM0ViFkfWgtNITX5g=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa543.patch";
      hash = "sha256-MGnp48C+0sST7+QLBKmo7rNZBIKdzvYJdejStVtZGTc=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      url = "https://xenbits.xenproject.org/xsa/xsa509.patch";
      hash = "sha256-Ive95ewRsPe/Oq2NpqkcgXwKAi8pKJAF4eGQ9IkgM9A=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa510.patch";
      hash = "sha256-RxCN2TMqeXVjHZhqxLvhWE40vUkD52RDYNyd9+6K9mA=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa511.patch";
      hash = "sha256-y7TVcoXpeJoXnMOk1ESWyW53JbBTf8urrNYpwtmft/A=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa512-1.patch";
      hash = "sha256-Xky7ddRSd1d+Y/voEmsyiyMsU7NX/WM2/yOviaLv5gU=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa512-2.patch";
      hash = "sha256-4LgqC1F22kFjiVWgiSb1hZazbBF2Fziiif0Scv+ynho=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa514.patch";
      hash = "sha256-Ez4IaQbsb27nmyfbrdUeuqaCLJY5YfkYS2Mh+Crlf2Q=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa515.patch";
      hash = "sha256-p4/eNfnR/KL1QZ+6Ml4eWyMibXr1DEcBzhQ6XrKVVhM=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa516.patch";
      hash = "sha256-k+3i0akBvIDz6EnEaas+tzzVFAD9/SAOpjBFA6WnDcA=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa517.patch";
      hash = "sha256-3IyzQwK3+rM0BulhaAUBQCceLp/AuiXZSKMHaCkeMy8=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa518.patch";
      hash = "sha256-/JGtNoreyCo7SNDVxCB9RuvpZLbWzJj8djcKp2jsEqE=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa519-1.patch";
      hash = "sha256-vQAUDNcfSm4fKqdNGnfJzURSEji33lWAFXmZ4Q8ByMc=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa519-2.patch";
      hash = "sha256-dycKGN8YptATwc2bF/q+GOx3pGm/GXIv5On0BJnUgDc=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa520.patch";
      hash = "sha256-E2m+OOm7slNFV8t6Yhvbfn7FtBRE63GkCXMImQkDpnc=";
    })

    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa523-1.patch";
      hash = "sha256-/qCwbfdTPceZHReFDgLTuj5maaMk+N3gv/gADnv34ag=";
    })
    (fetchpatch {
      url = "https://xenbits.xenproject.org/xsa/xsa523-2.patch";
      hash = "sha256-3b93RK4inVHFTVZjc5f1KSIbxpiPJah3MQ93wXSeVsM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-airf4+QjornWQ9aH+cCpKzgVoLbsNduurXySDAv8clY=";
=======
<<<<<<< HEAD
    hash = "sha256-airf4+QjornWQ9aH+cCpKzgVoLbsNduurXySDAv8clY=";
=======
    hash = "sha256-ux5mDeCIelxrbkoo3bsUXuXjbpAvqTkC8djzrl8B828=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-ux5mDeCIelxrbkoo3bsUXuXjbpAvqTkC8djzrl8B828=";
=======
    hash = "sha256-airf4+QjornWQ9aH+cCpKzgVoLbsNduurXySDAv8clY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
