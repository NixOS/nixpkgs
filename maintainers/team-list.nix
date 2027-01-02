/*
  List of maintainer teams.
    name = {
      members = [ maintainer1 maintainer2 ];
      scope = "Maintain foo packages.";
      shortName = "foo";
      enableFeatureFreezePing = true;
      github = "my-subsystem";
    };

  where

  - `members` is the list of maintainers belonging to the group,
  - `scope` describes the scope of the group.
  - `shortName` short human-readable name
  - `enableFeatureFreezePing` will ping this team during the Feature Freeze announcements on releases
    - There is limited mention capacity in a single post, so this should be reserved for critical components
      or larger ecosystems within nixpkgs.
  - `github` will ping the specified GitHub team and sync the `members`, `scope` and `shortName` fields from it
  - `githubId` will be set automatically based on `github`

  If `github` is specified and you'd like to be added to the team, contact one of the `githubMaintainers` of the team:

      nix eval -f lib teams.someTeam.githubMaintainers --json | jq

  More fields may be added in the future.

  When editing this file:
   * keep the list alphabetically sorted
   * test the validity of the format with:
       nix-build lib/tests/teams.nix
*/

{ lib }:
with lib.maintainers;
{
  # keep-sorted start case=no numeric=no block=yes newline_separated=yes
  acme = {
    members = [
      arianvp
      emily
      m1cr0man
    ];
    scope = "Maintain ACME-related packages and modules.";
    shortName = "ACME";
    enableFeatureFreezePing = true;
  };

  agda = {
    github = "agda";
  };

  android = {
    github = "android";
    enableFeatureFreezePing = true;
  };

  apparmor = {
    scope = "AppArmor-related modules, userspace tool packages and profiles";
    shortName = "apparmor";
    members = [
      julm
      thoughtpolice
      grimmauld
    ];
  };

  bazel = {
    members = [
      cbley
      groodt
      boltzmannrain
    ];
    scope = "Bazel build tool & related tools https://bazel.build/";
    shortName = "Bazel";
    enableFeatureFreezePing = true;
  };

  beam = {
    github = "beam";
    enableFeatureFreezePing = true;
  };

  blockchains = {
    members = [
      mmahut
      RaghavSood
    ];
    scope = "Maintain Blockchain packages and modules.";
    shortName = "Blockchains";
  };

  boot-security = {
    github = "boot-security";
  };

  budgie = {
    members = [
      bobby285271
      getchoo
    ];
    scope = "Maintain Budgie desktop environment";
    shortName = "Budgie";
  };

  buildbot = {
    members = [
      lopsided98
      mic92
    ];
    scope = "Maintain Buildbot CI framework";
    shortName = "Buildbot";
  };

  c = {
    members = [
      mic92
    ];
    scope = "Maintain C libraries and tooling.";
    shortName = "C";
    enableFeatureFreezePing = true;
  };

  categorization = {
    github = "categorization";
  };

  ci = {
    github = "nixpkgs-ci";
  };

  cinnamon = {
    members = [
      bobby285271
      mkg20001
    ];
    scope = "Maintain Cinnamon desktop environment and applications made by the Linux Mint team.";
    shortName = "Cinnamon";
    enableFeatureFreezePing = true;
  };

  cockpit = {
    members = [
      alexandru0-dev
      andre4ik3
      lucasew
    ];
    scope = "Maintain Cockpit and official plugins by the Cockpit project.";
    shortName = "Cockpit";
  };

  coq = {
    members = [
      cohencyril
      Zimmi48
      # gares has no entry in the maintainers list
      siraben
      vbgl
      alizter
      stepbrobd
    ];
    scope = "Maintain the Coq theorem prover and related packages.";
    shortName = "Coq";
    enableFeatureFreezePing = true;
  };

  cosmic = {
    github = "cosmic";
    enableFeatureFreezePing = true;
  };

  cosmopolitan = {
    members = [
      bbjubjub
      tomberek
    ];
    scope = "Maintain the Cosmopolitan LibC and related programs.";
    shortName = "Cosmopolitan";
  };

  # FIXME: Tombstone. Remove when references have been replaced with `teams.cudaB`.
  # TODO: Find out why.
  cuda = {
    # aliases = [ "Nixpkgs CUDA", "NixOS CUDA", "Nix CUDA", "CUDA Team", "@NixOS/cuda-maintainers" ];
    shortName = "CUDA";
    members = [ ];

    scope = ''
      Nixpkgs CUDA Team has acknowledged its split on September 25th, 2026
      during NixCon Krakow.

      Supporting GPU-Accelerated Scientific Computing.
      Package CUDA-enabled packages.

      Find out whether non-owner employee maintainers are compatible with volunteer maintainers.
      Find out whether non-owner employee maintainers are compatible with self-employed maintainers.

      Resolve patchelf exception and NVIDIA ghosting problems.
      Resolve unfree cache problem.
      Resolve untested SciComp, HPC, GPGPU, and unfree software problem.
      Resolve hardware access, SLURM-like resource allocation, scheduling affinity in derivations.
      Resolve libcuda.problem on NixOS, non-NixOS problem.
      Resolve cudart-libcuda forward- and backward-compat problem.
      Resolve stdenv and cc-wrapper compatibility problems, libcuda-libstdc++ problems.
      Resolve pytorch, tensorflow being unmaintainable.
      Resolve unaffordable bootstrap problem, rebuild frequency problems.
      Resolve cudatoolkit and closure size problems.
      Resolve cmake support problems.
      Resolve cross problems.
      Resolve old HPC clusters problems: network fs, no namespaces, no chroot, stat storm.
      Resolve ld.so "dependency injection"/resolution order, LD_LIBRARY_PATH, RPATH v. RUNPATH, "LD_LIBRARY_OVERRIDE", "LD_LIBRARY_FALLBACK".
      Et c.
    '';
  };

  # Starting late 2024
  cudaA = {
    # aliases = [ "SciComp" ];
    shortName = "cudaA";
    members = [
      SomeoneSerge
    ];
    scope = ''
      Currently inactive.

      Supporting GPU-Accelerated Scientific Computing.
      Towards self-employed maintainership.

      Make it possible for self-employed maintainers derive or combine with running profitable SMEs from Nixpkgs maintainership.
      Force Nixpkgs CUDA and Nixpkgs to behave as "ruthless capitalist" entities
      when negotiating with Big Tech, Finance, "AI", or Military consumers.
      Reduce maintainers' perverse incentives and COIs
      rooted in their material conditions: employment, sedentism, non-ownership and lack of assets,
      inability to afford to lose a source of income, inability to cross borders.
    '';
  };

  # FIXME: Choose a name.
  # NOTE: SomeoneSerge suggests: "NV", "NVIDIA". SomeoneSerge asks to avoid
  # occurrences of "CUDA" in the name so as to avoid the split having been
  # ignored and forgotten, or creating the impression that `cudaB` is "the one true cuda team".
  cudaB = {
    shortName = "cudaB";
    members = [
      YorikSar # Starting Autumn 2025
      GaetanLepage # Starting Winter 2026?
      connorbaker # Starting Spring 2026?
      # dhoffer # Starting with Foundation contract
      # Ron, Flox, Foundation, MODUS, Funders, SC
    ];
    scope = ''
      Package CUDA-enabled packages.

      Make it possible for non-owner employees to participate in maintainership and governance.
    '';
  };

  darwin = {
    github = "darwin-core";
    enableFeatureFreezePing = true;
  };

  dhall = {
    members = [
      Gabriella439
    ];
    scope = "Maintain Dhall and related packages.";
    shortName = "Dhall";
    enableFeatureFreezePing = true;
  };

  docker = {
    members = [
      roberth
      utdemir
    ];
    scope = "Maintain Docker and related tools.";
    shortName = "DockerTools";
  };

  docs = {
    github = "documentation-team";
    enableFeatureFreezePing = true;
  };

  dotnet = {
    members = [
      mdarocha
      corngood
      raphaelr
      jamiemagee
      anpin
      meenzen
    ];
    scope = "Maintainers of the .NET build tools and packages";
    shortName = "dotnet";
  };

  duxlabs = {
    members = [
      luckshiba
      marcusramberg
      MishowHD
    ];
    scope = "Maintain Dux Shell and related packages and modules from Dux Labs.";
    shortName = "Dux Labs";
  };

  electron = {
    members = [
      tomasajt
      yayayayaka
      teutat3s
    ];
    scope = "Maintainers of electron packages";
    shortName = "electron";
    enableFeatureFreezePing = true;
  };

  emacs = {
    members = [
      AndersonTorres
      adisbladis
      linj
      panchoh
    ];
    scope = "Maintain the Emacs editor and packages.";
    shortName = "Emacs";
  };

  enlightenment = {
    github = "enlightenment";
    enableFeatureFreezePing = true;
  };

  feel-co = {
    github = "feel-co";
  };

  flutter = {
    enableFeatureFreezePing = false;
    github = "flutter";
  };

  forgejo = {
    members = [
      adamcstephens
      bendlas
      christoph-heiss
      emilylange
      marie
      pyrox0
      tebriel
    ];
    scope = "Maintain the Forgejo code forge, packages and modules.";
    shortName = "Forgejo";
  };

  formatter = {
    github = "nix-formatting";
  };

  freedesktop = {
    github = "freedesktop";
  };

  gaming = {
    github = "gaming";
  };

  gcc = {
    members = [
      vcunat
      ericson2314
    ];
    scope = "Maintain GCC (GNU Compiler Collection) compilers";
    shortName = "GCC";
    enableFeatureFreezePing = true;
  };

  geospatial = {
    github = "geospatial";
    enableFeatureFreezePing = true;
  };

  gitlab = {
    members = [
      gabyx
      krav
      leona
      talyz
      yayayayaka
    ];
    scope = "Maintain gitlab packages.";
    shortName = "gitlab";
  };

  gnome = {
    github = "gnome";
    enableFeatureFreezePing = true;
  };

  gnome-circle = {
    github = "gnome-circle";
  };

  golang = {
    github = "golang";
    enableFeatureFreezePing = true;
  };

  graalvm-ce = {
    members = [
      bandresen
      hlolli
      glittershark
      ericdallo
    ];
    scope = "Maintain GraalVM Community Edition packages.";
    shortName = "GraalVM-CE";
  };

  haskell = {
    github = "haskell";
    enableFeatureFreezePing = true;
  };

  home-assistant = {
    members = [
      dotlambda
      hexa
    ];
    scope = "Maintain the Home Assistant ecosystem";
    shortName = "Home Assistant";
  };

  hyprland = {
    github = "hyprland";
    enableFeatureFreezePing = true;
  };

  infisical = {
    members = [ akhilmhdh ];
    scope = "Maintain Infisical";
    shortName = "Infisical";
  };

  java = {
    github = "java";
    enableFeatureFreezePing = true;
  };

  jetbrains = {
    members = [
      theCapypara
      jamesward
    ];
    shortName = "Jetbrains";
    scope = "Maintainers of the Jetbrains IDEs in nixpkgs";
  };

  jitsi = {
    members = [
      novmar
      ryantm
      lassulus
      yayayayaka
    ];
    scope = "Maintain Jitsi.";
    shortName = "Jitsi";
  };

  jupyter = {
    members = [
      GaetanLepage
      natsukium
      thomasjm
      haansn08
    ];
    scope = "Maintain Jupyter and related packages.";
    shortName = "Jupyter";
  };

  k3s = {
    github = "k3s";
  };

  kodi = {
    members = [
      aanderse
      cpages
      dschrempf
      kazenyuk
      minijackson
      peterhoeg
    ];
    scope = "Maintain Kodi and related packages.";
    shortName = "Kodi";
  };

  kubernetes = {
    github = "kubernetes";
  };

  libretro = {
    members = [
      iedame
      igorcafe
      thiagokokada
    ];
    scope = "Maintain Libretro, RetroArch and related packages.";
    shortName = "Libretro";
  };

  linux-kernel = {
    github = "linux-kernel";
  };

  lisp = {
    github = "lisp";
    enableFeatureFreezePing = true;
  };

  lix = {
    github = "lix-maintainers";
    enableFeatureFreezePing = true;
  };

  llvm = {
    github = "llvm";
    enableFeatureFreezePing = true;
  };

  lomiri = {
    members = [ OPNA2608 ];
    scope = "Maintain Lomiri desktop environment and related packages.";
    shortName = "Lomiri";
    enableFeatureFreezePing = true;
  };

  loongarch64 = {
    github = "loongarch64";
    enableFeatureFreezePing = true;
  };

  lua = {
    github = "lua";
    enableFeatureFreezePing = true;
  };

  lumina = {
    github = "lumina";
    enableFeatureFreezePing = true;
  };

  lxc = {
    github = "lxc";
  };

  lxqt = {
    github = "lxqt";
    enableFeatureFreezePing = true;
  };

  marketing = {
    github = "marketing-team";
    enableFeatureFreezePing = true;
  };

  mate = {
    members = [
      bobby285271
      romildo
    ];
    scope = "Maintain Mate desktop environment and related packages.";
    shortName = "MATE";
    enableFeatureFreezePing = true;
  };

  matrix = {
    members = [
      ma27
      nickcao
      teutat3s
      transcaffeine
      skowalak
    ];
    scope = "Maintain the foundational packages of the Matrix ecosystem.";
    shortName = "Matrix";
  };

  minimal-bootstrap = {
    members = [
      alejandrosame
      aleksi
      emilytrau
      ericson2314
      jk
      pyrox0
      siraben
    ];
    scope = "Maintain the minimal-bootstrap toolchain and related packages.";
    shortName = "Minimal Bootstrap";
  };

  module-system = {
    members = [
      infinisil
      roberth
    ];
    scope = "Maintain the Nixpkgs module system.";
    shortName = "Module system";
    enableFeatureFreezePing = true;
  };

  neovim = {
    github = "neovim";
  };

  nextcloud = {
    members = [
      bachp
      britter
      dotlambda
      ma27
      provokateurin
      staticdev
    ];
    scope = "Maintain Nextcloud, its tests and the integration of applications.";
    shortName = "Nextcloud";
    enableFeatureFreezePing = true;
  };

  ngi = {
    members = [
      eljamm
      ethancedwards8
      phanirithvij
      prince213
    ];
    scope = "Maintain NGI-supported software.";
    shortName = "NGI";
  };

  nim = {
    github = "nim";
    enableFeatureFreezePing = true;
  };

  # keep in-sync with ci/OWNERS
  nix = {
    members = [
      artturin
      ericson2314
      lovesegfault
      mic92
      philiptaron
      roberth
      tomberek
      xokdvium
    ];
    scope = "Maintain the packaging for the Nix package manager itself.";
    shortName = "Nix packaging";
    enableFeatureFreezePing = true;
  };

  nixos-rebuild = {
    members = [ thiagokokada ];
    scope = "Maintain nixos-rebuild(-ng).";
    shortName = "nixos-rebuild";
    enableFeatureFreezePing = true;
  };

  node = {
    github = "node";
    enableFeatureFreezePing = true;
  };

  obs = {
    github = "obs";
  };

  ocaml = {
    github = "ocaml";
    enableFeatureFreezePing = true;
  };

  octodns = {
    members = [ anthonyroussel ];
    scope = "Maintain the ecosystem around OctoDNS";
    shortName = "OctoDNS";
  };

  openstack = {
    members = [
      SuperSandro2000
      anthonyroussel
      vinetos
    ];
    scope = "Maintain the ecosystem around OpenStack";
    shortName = "OpenStack";
  };

  pantheon = {
    github = "pantheon";
    enableFeatureFreezePing = true;
  };

  perl = {
    members = [
      sgo
      marcusramberg
    ];
    scope = "Maintain the Perl interpreter and Perl packages.";
    shortName = "Perl";
    enableFeatureFreezePing = true;
  };

  php = {
    github = "php";
    enableFeatureFreezePing = true;
  };

  podman = {
    github = "podman";
  };

  postgres = {
    github = "postgres";
    enableFeatureFreezePing = true;
  };

  pulumi = {
    scope = "Maintains the Pulumi IaC tool and its language-specific SDKs";
    shortName = "Pulumi";
    members = [
      nicoo
      tie
      untio11
    ];
  };

  python = {
    members = [
      hexa
    ];
    scope = "Maintain the Python interpreter and related packages.";
    shortName = "Python";
    enableFeatureFreezePing = true;
  };

  qt-kde = {
    github = "qt-kde";
    enableFeatureFreezePing = true;
  };

  r = {
    members = [
      b-rodrigues
      bcdarwin
      jamespeapen
      jbedo
      kupac
    ];
    scope = "Maintain the R programming language and related packages.";
    shortName = "R";
    enableFeatureFreezePing = true;
  };

  radicle = {
    github = "radicle";
  };

  redis = {
    github = "redis";
  };

  rocm = {
    github = "rocm";
  };

  rust = {
    github = "rust";
    enableFeatureFreezePing = true;
  };

  sage = {
    members = [
      raskin
      collares
    ];
    scope = "Maintain SageMath and the dependencies that are likely to break it.";
    shortName = "SageMath";
  };

  sdl = {
    github = "sdl";
    enableFeatureFreezePing = true;
  };

  security-review = {
    github = "security-review";
  };

  stardust-xr = {
    members = [
      pandapip1
      technobaboo
    ];
    scope = "Maintain Stardust XR packages";
    shortName = "StardustXR";
  };

  stdenv = {
    enableFeatureFreezePing = true;
    github = "stdenv";
  };

  steam = {
    members = [
      atemu
      k900
      mkg20001
    ];
    scope = "Maintain steam module and packages";
    shortName = "Steam";
  };

  swift = {
    members = [
      reckenrode
      samasaur
      stephank
    ];
    scope = "Maintain Swift compiler suite for NixOS.";
    shortName = "Swift";
    enableFeatureFreezePing = true;
  };

  systemd = {
    github = "systemd";
    enableFeatureFreezePing = true;
  };

  tenstorrent = {
    github = "tenstorrent";
  };

  test-driver = {
    github = "test-driver";
    enableFeatureFreezePing = true;
  };

  tts = {
    members = [ mic92 ];
    scope = "coqui-ai TTS (formerly Mozilla TTS) and leaf packages";
    shortName = "coqui-ai TTS";
  };

  windows = {
    members = [
      RossSmyth
      eveeifyeve
      ericson2314
      puffnfresh
    ];
    scope = "Maintains the windows package set";
    shortName = "Windows";
  };

  xen = {
    enableFeatureFreezePing = true;
    github = "xen-project";
  };

  xfce = {
    members = [
      bobby285271
      romildo
      muscaln
    ];
    scope = "Maintain Xfce desktop environment and related packages.";
    shortName = "Xfce";
    enableFeatureFreezePing = true;
  };

  xr = {
    github = "xr";
  };

  zig = {
    members = [
      RossComputerGuy
    ];
    scope = "Maintain the Zig compiler toolchain and nixpkgs integration.";
    shortName = "Zig";
    enableFeatureFreezePing = true;
  };
  # keep-sorted end
}
