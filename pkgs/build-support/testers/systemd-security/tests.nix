{
  lib,
  runCommand,
  testers,
  writeText,
}:
let
  unit = writeText "hardened.service" ''
    [Service]
    ExecStart=/bin/true
    DynamicUser=true
    CapabilityBoundingSet=
    PrivateDevices=true
    PrivateNetwork=true
    ProtectSystem=strict
    ProtectHome=true
    ProtectKernelTunables=true
    ProtectKernelModules=true
    ProtectKernelLogs=true
    ProtectControlGroups=true
    ProtectClock=true
    ProtectHostname=true
    ProtectProc=invisible
    ProcSubset=pid
    RestrictAddressFamilies=none
    RestrictNamespaces=true
    RestrictRealtime=true
    LockPersonality=true
    MemoryDenyWriteExecute=true
    SystemCallArchitectures=native
    SystemCallFilter=@system-service
    SystemCallFilter=~@privileged @resources
    IPAddressDeny=any
    UMask=0077
    DevicePolicy=closed
  '';
in
lib.recurseIntoAttrs {
  below = testers.systemdSecurity {
    inherit unit;
    maxExposure = 1;
  };
  directory = testers.systemdSecurity {
    unit = runCommand "unit-hardened.service" { } ''
      mkdir "$out"
      cp ${unit} "$out/hardened.service"
    '';
    maxExposure = 1;
  };
  directory-two-files = testers.testBuildFailure' {
    drv = testers.systemdSecurity {
      unit = runCommand "units" { } ''
        mkdir "$out"
        cp ${unit} "$out/a.service"
        cp ${unit} "$out/b.service"
      '';
      maxExposure = 1;
    };
    expectedBuilderExitCode = 2;
    expectedBuilderLogEntries = [ "must contain exactly one unit file" ];
  };
  above = testers.testBuildFailure' {
    drv = testers.systemdSecurity {
      inherit unit;
      maxExposure = 0;
    };
    expectedBuilderLogEntries = [ "Overall exposure level" ];
  };
}
