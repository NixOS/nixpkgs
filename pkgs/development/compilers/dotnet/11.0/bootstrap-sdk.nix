{
  buildAspNetCore,
  buildNetRuntime,
  buildNetSdk,
  fetchNupkg,
}:

# v11.0 (active)

let
  commonPackages = [
    (fetchNupkg {
      pname = "Microsoft.NET.ILLink.Tasks";
      version = "11.0.0";
      hash = "sha512-RkPFHxgjzoPhOne9ujHLjGj1PnxtWTUbuntGPA0tRp4mXzvTamWNqO5h5JUj2FmPsPWlj73wY5JBUVWtWi13/A==";
    })
  ];

  hostPackages = {
    linux-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-arm64";
        version = "11.0.0";
        hash = "sha512-NmDXtioFmF/8XbCH/jTtoX8vGoa4Pw60vmqfsUHF9kiZ0eS88oOajDJcL/T+GY1NFUYqZlzP4v1euHO5Ew9WFQ==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm64.Microsoft.NETCore.ILAsm";
        version = "11.0.0";
        hash = "sha512-sQe0emdPCBvY0eU5CIFAgMFHXFrji2Xcg8L2coj7+tM0voDcGmmasn86vgly33F33L85iM78St1s+sU9VbBYLA==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm64.Microsoft.NETCore.ILDAsm";
        version = "11.0.0";
        hash = "sha512-aa91Rojg06L7XTiTJzMVs6mxnNdqDlMFDHADlnCW7D92vr12+QPPEjAA9JQFS7V++PSW0nTjoyOt7mJqXNz7ow==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm64.Microsoft.DotNet.ILCompiler";
        version = "11.0.0";
        hash = "sha512-GBpS42JV6HFr3UyQxF1l+4eHEpWsF+TfzkCqLMCRHTlZMVdRpPAYZ7ulGgJrOSWyEaonq8dfRcQWO921t65V1A==";
      })
    ];
    linux-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-x64";
        version = "11.0.0";
        hash = "sha512-Q+UdOC3WgtWBYQGeqZvXnK1yleWvjUATwO4dZ4jeyvZsO7o0MtuFEgLG7Zk4Rwpiv2kU/Hg6KG4JRZHNTrQzGg==";
      })
      (fetchNupkg {
        pname = "runtime.linux-x64.Microsoft.NETCore.ILAsm";
        version = "11.0.0";
        hash = "sha512-zkGuXWn6hvqiYaUrxV0UE6QZEZoZhEVrqfjppiWlw2zfavr3GBCQ3l6OS6JBAjC7hW/J78YqCFrA3OOY45D4GA==";
      })
      (fetchNupkg {
        pname = "runtime.linux-x64.Microsoft.NETCore.ILDAsm";
        version = "11.0.0";
        hash = "sha512-3Wu/iM/dd8zoiXU4IoVm0cnY/W5ItaIx6oYZdd+YsNPaGCVzoJ7pCvGZl7/dvJhYul8CWBCixf5HF8CuduMK4Q==";
      })
      (fetchNupkg {
        pname = "runtime.linux-x64.Microsoft.DotNet.ILCompiler";
        version = "11.0.0";
        hash = "sha512-zt/Zq9OMgryacFiq7sXbUv71lG7Td/MpYDiUoa1BHUgauqWMOEuwxKjmn9lxKMxsUkUPtpA/7I4pYeJ2mwbZ0A==";
      })
    ];
    osx-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.osx-arm64";
        version = "11.0.0";
        hash = "sha512-v+ZwkFL7RNA8zITberrf5S2VmavnnEsa1Qwjv59x+W/t13UOtGPadz9MqOotEw1kPqjw15FUL0tmidd8P9YWVA==";
      })
      (fetchNupkg {
        pname = "runtime.osx-arm64.Microsoft.NETCore.ILAsm";
        version = "11.0.0";
        hash = "sha512-AWAcuqqRA7G8CNR/7Gkb8GpncVsswsLiKUvDCfn6LCTU4WN+HIXr1dww5SXu+CmKedU9si5zvug2wZEIuJjEkg==";
      })
      (fetchNupkg {
        pname = "runtime.osx-arm64.Microsoft.NETCore.ILDAsm";
        version = "11.0.0";
        hash = "sha512-2XLQrVXEHphNfjhCYKGkpTLqQ5Y42w8Ax96zgcYYM6jk7cQwYj5/eP1PwrjUxMOdxqffWXrll58n0tp1LLdpgw==";
      })
      (fetchNupkg {
        pname = "runtime.osx-arm64.Microsoft.DotNet.ILCompiler";
        version = "11.0.0";
        hash = "sha512-jmd5E/MpDgZQHNuILvPzZWwmoO0B1ZpzFO0UZkOX4kwvOVZtFV6QKD8WRrNU/kc3KS8kIMEgsl6cdfUUyT6OTg==";
      })
    ];
    osx-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.osx-x64";
        version = "11.0.0";
        hash = "sha512-PXbtB4zdHlNDyd15huQP3jyl+Mg9ozNrrbLMOYybIz3SHu9pi6IRjVRYo4Wju2YDDF5MiqqVyC5X3IVEATqDww==";
      })
      (fetchNupkg {
        pname = "runtime.osx-x64.Microsoft.NETCore.ILAsm";
        version = "11.0.0";
        hash = "sha512-nfmAKsBUW+bQlLHcqoOY/mRynAgZ44q6liTbWfzrUaIyk4bHYwSQt6TZ7Mthl+Q6oIxetFhFVfXK4FwhDcP9NQ==";
      })
      (fetchNupkg {
        pname = "runtime.osx-x64.Microsoft.NETCore.ILDAsm";
        version = "11.0.0";
        hash = "sha512-mvS1PV9lCspAEQUCXnBVGrzm10lJpMHzWoUJW3SkLP7604Ym/jpdKpM/cAu/JWMJUrMqq8an161Kh86NNG44xQ==";
      })
      (fetchNupkg {
        pname = "runtime.osx-x64.Microsoft.DotNet.ILCompiler";
        version = "11.0.0";
        hash = "sha512-xJzsd0RejwW0QS3eeHdE7DOg0r9gChvOUdURR/2RgL5DTdr5EJv8mYnHsiKQ7RGI+oxy0zsvcJhoCkOOP7TDyQ==";
      })
    ];
  };

  targetPackages = {
    linux-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-arm64";
        version = "11.0.0";
        hash = "sha512-V3VbsbAZcDWwyGK1HwrzQqA6ObroXDlHurPYzpvELA59drHf4FPv9XuBu5fZdhBiMpm/CVRlZSnLeVjdnpeZ2Q==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-arm64";
        version = "11.0.0";
        hash = "sha512-lTVX2CM57vfwDLs49QSjmRzalPWmilKqia9f0BTMHPnj9oJogZC01zJwajpPJwnEUAFQJ2BxjzA1n4+QASpw4w==";
      })
    ];
    linux-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-x64";
        version = "11.0.0";
        hash = "sha512-7G7Rtb4wsazwSr4Q8XOwwfjfSPRw2id2hcKCGu58tuatIXSMVqFbbJqFfmdY4KugZgSKZEzK6q0J/4Lj7kY4FA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-x64";
        version = "11.0.0";
        hash = "sha512-92vCWKQbiW9T2QgCRTwiHVHpxpv8fDAOiCRUnlO9QkLhd2oWGKJt9zhHN4mbd7Al/WmBwD+tF0Jt8Ux5Ofox7g==";
      })
    ];
    osx-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.osx-arm64";
        version = "11.0.0";
        hash = "sha512-H/5FYjmxS6EavtoMjj0j46mIWnm6UcxN9wNoUS2kT7T6p4W3cDgo39EwIvICHF+9c9IClm8pJV8APiN5M/oShQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.osx-arm64";
        version = "11.0.0";
        hash = "sha512-9T8ZXN3SkJm44FH8jTmnLzA0mko1En59lwP44/+EYFRE3XicwNA+jmMD/69YOHhRl7IU/AH58wtbCuBjVERKNQ==";
      })
    ];
    osx-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.osx-x64";
        version = "11.0.0";
        hash = "sha512-VhPErZwrz0HgWuCiMfQ+1gI9QrvmPvIygyepgPrKRQwRUwpQhjxcTcB//5IBJ3y/NUSxKdDCAA6EYDq2Bk77Zw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.osx-x64";
        version = "11.0.0";
        hash = "sha512-q4K/FhMiozgVKxkxPeEb6TkotvLLEPdWXq+eZdDLlrqqVI5mkxI74dzlZEEvgxQTlXU83m1RRhqLZXkv0d1tgA==";
      })
    ];
  };

in
rec {
  release_11_0 = "11.0.0";

  aspnetcore_11_0 = buildAspNetCore {
    version = "11.0.0";
    srcs = {
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.0/aspnetcore-runtime-11.0.0-linux-arm64.tar.gz";
        hash = "sha512-EaYlxaFmJ8+zAXlWcPPuId60Cw0fFqykASUbO1qxAgXLXvhM2qJyWk5qmmJ+y57lgjGLdggVA5df7auITvfqSA==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.0/aspnetcore-runtime-11.0.0-linux-x64.tar.gz";
        hash = "sha512-T5TWWnxTS4LSUVPhx0DRqH2by8kYeTXWn7FPnd5fsoTmkwK94/4oGP+W6awMYtQ4Wqpo2Pbzy2ACqjnIWaJS8w==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.0/aspnetcore-runtime-11.0.0-osx-arm64.tar.gz";
        hash = "sha512-YC0BTRu8YnfUr8kqau4RwuqRdzlmmL6RuwHMuwQMqgq+jAaQuSq6vrCdZ6DrYgHCfiBq4kJRp3siyu7CcwyVbw==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.0/aspnetcore-runtime-11.0.0-osx-x64.tar.gz";
        hash = "sha512-zWNOAeqnJ1I+7JEzcGaDESGqtKoly+rTEab8C6A+o00hOLHYADgYO2xYRtNjk2Jr/6Xqa4hSabcrTBEKU6+U1w==";
      };
    };
  };

  runtime_11_0 = buildNetRuntime {
    version = "11.0.0";
    srcs = {
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.0/dotnet-runtime-11.0.0-linux-arm64.tar.gz";
        hash = "sha512-tiTmR8cuj2Kg0YaqlqrRsRNzLow58BC+b5XsAm/rJjMYfjPyTDr1Fo2qodm0uwu5w5b20XLRhmC5Zzu1B/qfRQ==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.0/dotnet-runtime-11.0.0-linux-x64.tar.gz";
        hash = "sha512-0IRuetSmsH/j+3wDOjgeaTjsFq++C390VP8vm1gkfLvDV1jMeFr0JDhcRXLIAQYMvWVqgi72JPSQfTzBChaggA==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.0/dotnet-runtime-11.0.0-osx-arm64.tar.gz";
        hash = "sha512-HgmUPA/FgOR4FyaptyZLNeUFLHgSlhmxArKVlS9qh+GAXc6Fhk7aDdkTqzjaR2SbqWqAQ6Y43AvpeWhepvzHLQ==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.0/dotnet-runtime-11.0.0-osx-x64.tar.gz";
        hash = "sha512-HlzCyoSZG1NyBRdAgjNq2UHhYS6j8WMZOtZ66UzyF1LPWQOdkiXPF0gWXk/rlclTWQC795EIFEvmEE3xROyl6A==";
      };
    };
  };

  sdk_11_0_1xx = buildNetSdk {
    version = "11.0.100";
    srcs = {
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.100/dotnet-sdk-11.0.100-linux-arm64.tar.gz";
        hash = "sha512-z6JIuxN3YG6GhgL7W01m+ha3VGFWWTk30ZgvfyFC5t7XbXHEom79q5n4fEarQMPGcqsbV+9/olRJ7+WxQKVa9A==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.100/dotnet-sdk-11.0.100-linux-x64.tar.gz";
        hash = "sha512-G+ycyi7GibHoAkW4TytTyUQdGqbazPLOsnSQdov/qVlU+lhb0nXe8xBp2HTVQ9m6nmWR/preLb2fNOxcD9AFDA==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.100/dotnet-sdk-11.0.100-osx-arm64.tar.gz";
        hash = "sha512-bIl44KjySgS2mlOf4p7fDGjjJH5G4kr7SSDuR54s4SVrF/3wYm+INbnHQ3hMCLQOyyWr3Y3Un8mdBA2vHdtN4g==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.100/dotnet-sdk-11.0.100-osx-x64.tar.gz";
        hash = "sha512-jpyINcTR7Y4wRfGgDlgxsCj7CQFh0ay+tuiyaILLeD/xirBPR4E0v1G1OPK+y7+ZlzfBjxfFaO83+5SpGgPWpQ==";
      };
    };
    inherit commonPackages hostPackages targetPackages;
    runtime = runtime_11_0;
    aspnetcore = aspnetcore_11_0;
  };

  sdk = sdk_11_0;

  sdk_11_0 = sdk_11_0_1xx;
}
