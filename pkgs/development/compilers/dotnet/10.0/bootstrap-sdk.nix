{
  buildAspNetCore,
  buildNetRuntime,
  buildNetSdk,
  fetchNupkg,
}:

# v10.0 (active)

let
  commonPackages = [
    (fetchNupkg {
      pname = "Microsoft.NET.ILLink.Tasks";
      version = "10.0.15";
      hash = "sha512-q/cuZxi8XPwa4dpK+7y9t3KoL7T6qQZUtIqqN96YKx1Kcgr/bhD0K3U+OaLlrWVn6R23UrsEr8FARqKYVuE3Zg==";
    })
  ];

  hostPackages = {
    linux-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-arm64";
        version = "10.0.15";
        hash = "sha512-btXdn8lQ4CPmQjM8TQQMyTaSQlKLcfTPOVj0BsbJZFdbR34hconW1RWdXfKjfSafHIZHOv3IJo6yu9GEbYgS3A==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm64.Microsoft.NETCore.ILAsm";
        version = "10.0.15";
        hash = "sha512-71GIp1OhZGsYEOxil5gHVc89GFeFMdp14q5I4tyz9RDZYhsnW3+2xgKT4eMztIPRg1g4hCS68gMcg7aB6oU2pw==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm64.Microsoft.NETCore.ILDAsm";
        version = "10.0.15";
        hash = "sha512-pGY3FFHJINc/U5oyXwhAqEHanKJKmX4uZt/RfI+GYwnBb32nvTl4y5+wHdYAryv9WwgG5SEX3jcHNoMADxKA6g==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm64.Microsoft.DotNet.ILCompiler";
        version = "10.0.15";
        hash = "sha512-wdBX6mEaOy+d5ym+jb+vQdal7ZIL4DaAvlRdk4OzAvmMSEU742SH5849sNfkiRVhR92+l2bmNNpXKDhEKD8EiA==";
      })
    ];
    linux-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-x64";
        version = "10.0.15";
        hash = "sha512-gkB3UfLLb/+9KAb1/YK56HRKoieFkj9MTZBTLn0GRVrCx5WkoogVSKfIpIoxOWf0LJ1QbgrT6GOv+jueFAPKhg==";
      })
      (fetchNupkg {
        pname = "runtime.linux-x64.Microsoft.NETCore.ILAsm";
        version = "10.0.15";
        hash = "sha512-8VwVwWa+faPCpEBUe2++2VpU7hnvhqMHizk/Wbgm2lE3O30BeYfAZAgQlykbDcoUiGQJxM3XfGjWY0ABI1GxIA==";
      })
      (fetchNupkg {
        pname = "runtime.linux-x64.Microsoft.NETCore.ILDAsm";
        version = "10.0.15";
        hash = "sha512-8hR4SAjnWa9sE9jzQ3aoana5K9PE+HTnY6zKc5a4nlZEzxfpCmrGSd2s6SN1LPwGjgqAufGB6MNltbQGGPWNAg==";
      })
      (fetchNupkg {
        pname = "runtime.linux-x64.Microsoft.DotNet.ILCompiler";
        version = "10.0.15";
        hash = "sha512-dCRuO3McIYAtevwTUa2sbCxAu0ckBHElMekY0gye4871a7/zySLD2lP2pUVHMvCSvT9WngI14uKWDkGwRQVsSQ==";
      })
    ];
    osx-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.osx-arm64";
        version = "10.0.15";
        hash = "sha512-hnYcF8i539at9SWnB9t1b0ENkIt3lMsao1o6rlTA6ng50/DPuRCdvV4cNuQ2JCCWfaG64wC6iSvQf/ZomP6d9g==";
      })
      (fetchNupkg {
        pname = "runtime.osx-arm64.Microsoft.NETCore.ILAsm";
        version = "10.0.15";
        hash = "sha512-7mYe/jAWuelV+Zb6SzLmI6Om4/d/dMcNKZP8CySkThZQ2pHkWs3qTcikeix1Vh2TtCeO+HNtdlsxQfBz9Pk95Q==";
      })
      (fetchNupkg {
        pname = "runtime.osx-arm64.Microsoft.NETCore.ILDAsm";
        version = "10.0.15";
        hash = "sha512-w92PcUh2afAF0CWBHnPuLXPwmUvPLYZZmPhOuBOZcwHtqVeq81uM+qatlq/cs4LLRSuv6mkdwQZHmvaGMBc7Ow==";
      })
      (fetchNupkg {
        pname = "runtime.osx-arm64.Microsoft.DotNet.ILCompiler";
        version = "10.0.15";
        hash = "sha512-OZd0v8M+UrTCS9Ly2rz5uebluA12p+i52jmPzb8w9Wed9FnQKVBf3Pbv1PdxP4BbAffoD/PJhekRYa22rUX9Cg==";
      })
    ];
    osx-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.osx-x64";
        version = "10.0.15";
        hash = "sha512-VHBXj6SxE5bcH6VHC2I5WNOzZdZlWgzf9MiTL4+Is+orxNN1IHuIn4oFOM2B6DMcebMkil7PKP9cR1sw6TQCCg==";
      })
      (fetchNupkg {
        pname = "runtime.osx-x64.Microsoft.NETCore.ILAsm";
        version = "10.0.15";
        hash = "sha512-LHuN+EQkhlLfEsdCHNDOqTv8gIfe4PeXH6ZYMclEPUfuQOEj0RyerZwB1DQjzGiSLTkmUUzsGZt0vcBfMUrVGQ==";
      })
      (fetchNupkg {
        pname = "runtime.osx-x64.Microsoft.NETCore.ILDAsm";
        version = "10.0.15";
        hash = "sha512-1lrc2qTcj/F3Qaxcab7uIRCT2flEr1XyTJ/ctNB6vjwJVwOlC0Mc0h30srfpuR5OzFquKDYIZG5xsKal6a+RKw==";
      })
      (fetchNupkg {
        pname = "runtime.osx-x64.Microsoft.DotNet.ILCompiler";
        version = "10.0.15";
        hash = "sha512-BJzXfF/BPPqhLRyV7CAaIgLJKSSFT21Q1fTGf7KxvtzdN5Q4EOfWBSCVlSUoLEJthPiUje7fIjvUbwM6CZ0wBA==";
      })
    ];
  };

  targetPackages = {
    linux-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-arm64";
        version = "10.0.15";
        hash = "sha512-NnCT+hi3aWrNi03qZ2AY+QeemFz+HigO4qNYiAGuWslJZi5NsVXFplIgbBu6mttq7xLlFmglcJy08Kky0LSfPA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-arm64";
        version = "10.0.15";
        hash = "sha512-uyFmBiC5sVKn7/EIraL/ZL7/4jbEi6FBvfnZ5yh5hkBN4vd+72Dgggfl+wVOSdkCQWKj0Nq/MSRYNYZFTmtgng==";
      })
    ];
    linux-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-x64";
        version = "10.0.15";
        hash = "sha512-OY9hawrAFEnh1F0lbKMAcXRATMTPOoMDWwa2S23E0MPptyLgGcBVQeFEh3Xa2B3SMHlBDYpjKJAbokrJXamfow==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-x64";
        version = "10.0.15";
        hash = "sha512-Ak6y3EEqwNT/ZL5WEAoGbjxju8MisXpnRxYRynRifotaKEadhhWk5/z2KTvNbnRyAvMqrbN21TSnJY4NxZShxQ==";
      })
    ];
    osx-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.osx-arm64";
        version = "10.0.15";
        hash = "sha512-fPJFHROvWAFOVqvFF9f2+JBasV8RcuRvu9hDZIz2Nm/mnkjbnfNSMnpDy2XZurjuN/fiiC64spsB4P7NWe9T9g==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.osx-arm64";
        version = "10.0.15";
        hash = "sha512-UDRfvR+u0bf/7cn/gbFxOG+2Py6pAGXHBK4p//mrEGJopfTQ6cohTPL7LCcXdyaaOSMw0ggYfUwKh5EyjzTQmg==";
      })
    ];
    osx-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.osx-x64";
        version = "10.0.15";
        hash = "sha512-Ug0Q36zsJiyFQCJFjWe/niTz5HCR8KQOmU98HmhlAZjy8Tp/bT5H04MZzXdNz5TbvlSEqiJCOZ5lT9SUj8vykw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.osx-x64";
        version = "10.0.15";
        hash = "sha512-9C7IqzWTJkodw5bK4G+3XGCkwDeaTkG/sB5eNoFeOE5CdUDr40M+wykO5JcMr6iHaX1ilVoHxj6u6bRJAL7jTQ==";
      })
    ];
  };

in
rec {
  release_10_0 = "10.0.15";

  aspnetcore_10_0 = buildAspNetCore {
    version = "10.0.15";
    srcs = {
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.15/aspnetcore-runtime-10.0.15-linux-arm64.tar.gz";
        hash = "sha512-HYKmgihxwOdQ0tPTubJ2V9JKIIPrmZwveLObDNEIYheMssbSH5QVec1SG69XOKeNM3jldUxYlak9dUYTXrQOxg==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.15/aspnetcore-runtime-10.0.15-linux-x64.tar.gz";
        hash = "sha512-cEdRxtZxtyCTWhiEno8QzbaThUnpzyVJMFDryDipXrXLHKqZNtLtrjuFxZdXeO2SbptzbjolgthhQRurujIpww==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.15/aspnetcore-runtime-10.0.15-osx-arm64.tar.gz";
        hash = "sha512-aLjSAb4S49j4vZ47D1m1AJf7Og01svWZomm7Ju111bfDwArs0PxZebwiRVlVC2lKvgR9T5Ysy1i1DphfB+39cg==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.15/aspnetcore-runtime-10.0.15-osx-x64.tar.gz";
        hash = "sha512-WYGj/kMoWwJ3RY27M+xsPNtWH23jfvfMLRWjtcLWCGJYhxJMx/MbrkEqN7PMRD/odnFtgJ84mD+RJNK14zTHww==";
      };
    };
  };

  runtime_10_0 = buildNetRuntime {
    version = "10.0.15";
    srcs = {
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.15/dotnet-runtime-10.0.15-linux-arm64.tar.gz";
        hash = "sha512-4ui5B9nrbCOczPXB/mf9mnLFb93M7cqbpByKU/8DQpOzNf3Z96tQTwm/ez8WXg0U40/J6h8GzA6G0N+wbSdLag==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.15/dotnet-runtime-10.0.15-linux-x64.tar.gz";
        hash = "sha512-qQF311vIkfcaqBTd47z3ajVvWlBoJGafGJF1RFeVSj0Tty88oEyY+g/liFFKWngfioexeTDugCEFwU+e2ygxig==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.15/dotnet-runtime-10.0.15-osx-arm64.tar.gz";
        hash = "sha512-GFwmTZ5F8U2owLK0miTTp66kcZmag67teivxZEMCkqq8FdnCLS60SyZXak4zHKD2tWSAXrL2WI1aKQ8Ca4bM4A==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.15/dotnet-runtime-10.0.15-osx-x64.tar.gz";
        hash = "sha512-ErAh39pnKKsiK751m5ubbsVf82bucwmiHuYtOFya1RYRimsRgFgrByz9YINealiNbVnG2kWsn9qq/++LZYwpKg==";
      };
    };
  };

  sdk_10_0_1xx = buildNetSdk {
    version = "10.0.115";
    srcs = {
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.115/dotnet-sdk-10.0.115-linux-arm64.tar.gz";
        hash = "sha512-PS/GGjkT47pl8cYYjwoZPFjrIZwx/dGaDQerL07GY/w8UzjtM4KUG6xF9mbGybWNkIKnRkIjJE48pLGCldFkoA==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.115/dotnet-sdk-10.0.115-linux-x64.tar.gz";
        hash = "sha512-Ab8EjPBJWnzna+B7liPThcnZ8XIjfQJn3tJcMfSxlgTXTx0yjQ7l/mvPsjyyDEH7ByybhPzmWCwg7bHj2T6gEg==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.115/dotnet-sdk-10.0.115-osx-arm64.tar.gz";
        hash = "sha512-om4EkynKLgkSiCu10tI0K3jeibQDA99Gokl3R0WiZanv8F5PNOaGmitht8j8YoLpPQBtEE9pQz4gjcjHyXkeHQ==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.115/dotnet-sdk-10.0.115-osx-x64.tar.gz";
        hash = "sha512-GTWqAqUrFgRZbAo2OB3IdzMIb8ilk1dI0QvH/lg8k66joW64BubVRFPq4gLIKybO7CxbOcTHGmdN3aDRI0OYxA==";
      };
    };
    inherit commonPackages hostPackages targetPackages;
    runtime = runtime_10_0;
    aspnetcore = aspnetcore_10_0;
  };

  sdk = sdk_10_0;

  sdk_10_0 = sdk_10_0_1xx;
}
