{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  python3,
  zlib,
  openssh,
  openssl,
  pcre2,
  libiconv,
  staticBuild ? stdenv.hostPlatform.isStatic,
  # for passthru.tests
  libgit2-glib,
  python3Packages,
  gitstatus,
  nixVersions,
  llhttp,
  withGssapi ? false,
  withExperimentalSha256 ? false,
  krb5,
  version ? "1.9.8",
  hash ? "sha256-pDXdd2raiwBAxtG78WiuYn5nYw9FVkzjRLvZE5RtJCw=",
}:
let
  openssh' = openssh.override { withPAM = false; }; # pam introduces a cyclic dependency here, and is only linked in sshd which libgit2 does not use
in
stdenv.mkDerivation (finalAttrs: {
  pname = "libgit2";
  inherit version;
  # also check the following packages for updates: python3Packages.pygit2 and libgit2-glib

  strictDeps = true;
  __structuredAttrs = true;

  outputs = [
    "lib"
    "dev"
    "out"
  ];

  src = fetchFromGitHub {
    owner = "libgit2";
    repo = "libgit2";
    tag = "v${finalAttrs.version}";
    inherit hash;
  };

  # default ssh command is usually found by $PATH, but for nixpkgs it makes sense to point it at openssh package
  postPatch = ''
    substituteInPlace src/libgit2/transports/ssh_exec.c \
      --replace-fail 'const char *default_ssh_cmd = "ssh";' 'const char *default_ssh_cmd = "${lib.getExe openssh'}";'
  '';

  cmakeFlags =
    (
      if lib.versionAtLeast finalAttrs.version "2" then
        [
          "-DUSE_REGEX=pcre2"
          "-DUSE_HTTP_PARSER=llhttp"
          "-DUSE_SSH=ON"
          "-DUSE_COMPRESSION=zlib"
          (lib.cmakeBool "USE_AUTH_NEGOTIATE" withGssapi)
        ]
      else
        [
          "-DREGEX_BACKEND=pcre2"
          "-DUSE_HTTP_PARSER=llhttp"
          "-DUSE_SSH=ON"
          (lib.cmakeBool "USE_GSSAPI" withGssapi)
          (lib.cmakeBool "EXPERIMENTAL_SHA256" withExperimentalSha256)
        ]
    )
    ++ [
      "-DBUILD_SHARED_LIBS=${if staticBuild then "OFF" else "ON"}"
      "-DUSE_SSH=exec"
    ]
    ++ lib.optionals stdenv.hostPlatform.isWindows [
      "-DDLLTOOL=${stdenv.cc.bintools.targetPrefix}dlltool"
      # For ws2_32, referred to by a `*.pc` file
      "-DCMAKE_LIBRARY_PATH=${stdenv.cc.libc}/lib"
    ]
    ++ lib.optionals stdenv.hostPlatform.isOpenBSD [
      # openbsd headers fail with default c90
      "-DCMAKE_C_STANDARD=99"
    ];

  nativeBuildInputs = [
    cmake
    python3
    pkg-config
  ];

  buildInputs = [
    zlib
    openssl
    pcre2
    llhttp
  ]
  ++ lib.optional withGssapi krb5;

  propagatedBuildInputs = lib.optional (!stdenv.hostPlatform.isLinux) libiconv;

  doCheck = true;
  checkPhase = ''
    testArgs=(-v -xonline)

    # slow
    testArgs+=(-xclone::nonetwork::bad_urls)

    # failed to set permissions on ...: Operation not permitted
    testArgs+=(-xrepo::init::extended_1)
    testArgs+=(-xrepo::template::extended_with_template_and_shared_mode)

    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      # macOS 27 returns EINVAL where earlier versions returned ENOTEMPTY.
      testArgs+=(-xcheckout::icase::overwrites_links_for_folders_when_forced)
    ''}

    (
      set -x
      ./libgit2_tests ''${testArgs[@]}
    )
  '';

  # SHA-256 object format is standard in libgit2 >= 2.0 (EXPERIMENTAL_SHA256 was removed).
  postInstall =
    lib.optionalString (lib.versionOlder finalAttrs.version "2" && withExperimentalSha256)
      ''
        # Downstream Rust bindings (git2-rs / git2-sys) expect experimental headers
        # to be located at 'git2/experimental.h', but upstream libgit2 installs them
        # into 'git2-experimental/' when EXPERIMENTAL_SHA256 is enabled.
        ln -s git2-experimental $dev/include/git2
      '';

  passthru.tests =
    if lib.versionAtLeast finalAttrs.version "2" then
      let
        components = nixVersions.nixComponents_git.overrideScope (
          _: _: {
            libgit2 = finalAttrs.finalPackage;
          }
        );
      in
      {
        nix-fetchers = components.nix-fetchers-tests.tests.run;
      }
      //
        lib.optionalAttrs
          (
            stdenv.hostPlatform.isUnix
            && !stdenv.hostPlatform.isStatic
            && stdenv.buildPlatform.canExecute stdenv.hostPlatform
          )
          {
            nix-functional = components.nix-functional-tests;
          }
    else
      lib.mapAttrs (_: v: v.override { libgit2 = finalAttrs.finalPackage; }) {
        inherit libgit2-glib;
        inherit (python3Packages) pygit2;
        inherit (gitstatus) romkatv_libgit2;
      };

  meta = {
    changelog = "https://github.com/libgit2/libgit2/releases/tag/${finalAttrs.src.tag}";
    description = "Linkable library implementation of Git that you can use in your application";
    mainProgram = "git2";
    homepage = "https://libgit2.org/";
    license = with lib.licenses; WITH gpl2Only gccException20;
    platforms = lib.platforms.all;
    maintainers = [ ];
  };
})
