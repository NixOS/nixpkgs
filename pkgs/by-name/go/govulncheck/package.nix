{
  lib,
  buildGoLatestModule,
  fetchFromGitHub,
  replaceVars,
  versionCheckHook,
}:

buildGoLatestModule (finalAttrs: {
  pname = "govulncheck";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.10.0";
=======
<<<<<<< HEAD
  version = "1.10.0";
=======
  version = "1.11.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.11.0";
=======
  version = "1.10.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "golang";
    repo = "vuln";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-bpf9bf5D9nMet3wikioU/fRchzE6R0bQ9ErO0FGKQ7Q=";
=======
<<<<<<< HEAD
    hash = "sha256-bpf9bf5D9nMet3wikioU/fRchzE6R0bQ9ErO0FGKQ7Q=";
=======
    hash = "sha256-4PnN2EiWoTaKhjTfb53apEKACj4Pn5Tpo24OWaXRuOo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-4PnN2EiWoTaKhjTfb53apEKACj4Pn5Tpo24OWaXRuOo=";
=======
    hash = "sha256-bpf9bf5D9nMet3wikioU/fRchzE6R0bQ9ErO0FGKQ7Q=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [
    # patch in version information
    (replaceVars ./version.patch {
      inherit (finalAttrs) version;
    })
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  vendorHash = "sha256-tVHoUdJKPlSxYvUkKPAF9DLqFlc/IsdwVFtIJpZ9N7E=";
=======
<<<<<<< HEAD
  vendorHash = "sha256-tVHoUdJKPlSxYvUkKPAF9DLqFlc/IsdwVFtIJpZ9N7E=";
=======
  vendorHash = "sha256-5ynuZoQWrj/cS7k3XUCEXX6jx/k3lqdJzkzNs7qiEvA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  vendorHash = "sha256-5ynuZoQWrj/cS7k3XUCEXX6jx/k3lqdJzkzNs7qiEvA=";
=======
  vendorHash = "sha256-tVHoUdJKPlSxYvUkKPAF9DLqFlc/IsdwVFtIJpZ9N7E=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  subPackages = [
    "cmd/govulncheck"
  ];

  # Vendoring breaks tests
  doCheck = false;

  ldflags = [
    "-s"
    "-w"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  versionCheckProgramArg = [ "--version" ];

  meta = {
    homepage = "https://pkg.go.dev/golang.org/x/vuln/cmd/govulncheck";
    downloadPage = "https://github.com/golang/vuln";
    changelog = "https://github.com/golang/vuln/releases/tag/${finalAttrs.src.tag}";
    description = "Database client and tools for the Go vulnerability database, also known as vuln";
    mainProgram = "govulncheck";
    longDescription = ''
      Govulncheck reports known vulnerabilities that affect Go code. It uses
      static analysis of source code or a binary's symbol table to narrow down
      reports to only those that could affect the application.

      By default, govulncheck makes requests to the Go vulnerability database at
      https://vuln.go.dev. Requests to the vulnerability database contain only
      module paths, not code or other properties of your program. See
      https://vuln.go.dev/privacy.html for more. Set the GOVULNDB environment
      variable to specify a different database, which must implement the
      specification at https://go.dev/security/vuln/database.

      Govulncheck looks for vulnerabilities in Go programs using a specific
      build configuration. For analyzing source code, that configuration is the
      operating system, architecture, and Go version specified by GOOS, GOARCH,
      and the “go” command found on the PATH. For binaries, the build
      configuration is the one used to build the binary. Note that different
      build configurations may have different known vulnerabilities. For
      example, a dependency with a Windows-specific vulnerability will not be
      reported for a Linux build.
    '';
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      jk
      SuperSandro2000
    ];
  };
})
