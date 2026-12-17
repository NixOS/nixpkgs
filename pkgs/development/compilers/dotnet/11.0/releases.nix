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
      pname = "Microsoft.AspNetCore.App.Ref";
      version = "11.0.1";
      hash = "sha512-B41XvJ3HglXA2bUhxXNryUWo5wiJwVkwfPNdwKFwNb7lZd5CdVVoeADlkVRnKUoSnS8vcyr1n5BblMr6soGpuQ==";
    })
    (fetchNupkg {
      pname = "Microsoft.AspNetCore.App.Internal.Assets";
      version = "11.0.1";
      hash = "sha512-PnBhDnQNLyC4JdmwyIIM0lk2r6mwlu+FwEmrtLwmcHNQIKlkrls7+FZzQwxY+hQF+xdChj4OZ4dP+EkcsLou2g==";
    })
    (fetchNupkg {
      pname = "Microsoft.NETCore.DotNetAppHost";
      version = "11.0.1";
      hash = "sha512-W9iLZvuvqQYRx8PloGp4MXw8AqmB2Z64hJFz2ARXxREz/ItWO+py4d0beurNMWmUXqIj/MrvhNTyToGjrwTnfA==";
    })
    (fetchNupkg {
      pname = "Microsoft.NETCore.App.Ref";
      version = "11.0.1";
      hash = "sha512-auJEd70aJB8bbIUgYwEI4W215FRAcOTIBVTzvF99oao8F+VODo6uFk8EO9kI2iw1tPs64AsvkJ+TSYOTzcW8pA==";
    })
    (fetchNupkg {
      pname = "Microsoft.DotNet.ILCompiler";
      version = "11.0.1";
      hash = "sha512-A4McmLq8vX1bjT0n/X/JSqgPX2WfAsyqj+928HkIEVEdLXM+VXkxrnv2UaXoXgFPq0yAuWCp2tmzVCNBmmbRSw==";
    })
    (fetchNupkg {
      pname = "Microsoft.NET.ILLink.Tasks";
      version = "11.0.1";
      hash = "sha512-9TSTAXed0LFc0MZHBGn7s8yLdnbpn+PKo2uW3AfzjfsZdQfcEVUsvQHBseeU99uORNt0HQLUJtyIyG5l2E9Img==";
    })
  ];

  hostPackages = {
    linux-arm = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-arm";
        version = "11.0.1";
        hash = "sha512-CvhqRH0Gk6IDmjbXLZ4BO4Gv6hX0pRxhzGobI7F7Cl9McHoDEhA8pJ8B7ke5kryFWbEul27k4q07GthpfAodsg==";
      })
    ];
    linux-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-arm64";
        version = "11.0.1";
        hash = "sha512-h7HvawXi7I7v7vKHSxvSIatbEoUfTTIneJmMJcHMMsXXYU8dgNwcd4bB632ce5I+RK3gmj3JI06e1EQO6WvwrA==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm64.Microsoft.DotNet.ILCompiler";
        version = "11.0.1";
        hash = "sha512-D9A5E8Rej399ljYD45+TlV3CvLMwb8eNPm6Q5j17dNw9r9gAjJr8iL1CYPUXk5C3LdaqmCkEDHMTp0CsMuAXzw==";
      })
    ];
    linux-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-x64";
        version = "11.0.1";
        hash = "sha512-kWFDtNAbZFFQqzoxBfGdsGtux61oVJmcKfEbO4SbWOJdHwPtXgA0bYSKRaIMBQ31Bw+QjPTE7tkvp7Qn2IwhmA==";
      })
      (fetchNupkg {
        pname = "runtime.linux-x64.Microsoft.DotNet.ILCompiler";
        version = "11.0.1";
        hash = "sha512-TzvL5Ag9ATz4S5yrbb9mr+66Uv9VMf1lztR0OSCyoTzgH4fdXFpR10xUB6yG3+wfMej6d5oYcUeilwRGHhCe3Q==";
      })
    ];
    linux-musl-arm = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-musl-arm";
        version = "11.0.1";
        hash = "sha512-Ii2IFmTGgHinxvehEWPhYR4RnI5fsiTiSble/yAhj3AbOG9UGmPHA6RmQQcX2I3syg78blDJzBzx9cYZkBxX/g==";
      })
    ];
    linux-musl-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-musl-arm64";
        version = "11.0.1";
        hash = "sha512-GrIG3/NLjeBPLOnPlE93Nxmu7l7aR0SH5s+WVYLOPd8OT2H4GzT/oMUxNrcZXx9CQnpJ73Q3wm8AWwHmVzJyYQ==";
      })
      (fetchNupkg {
        pname = "runtime.linux-musl-arm64.Microsoft.DotNet.ILCompiler";
        version = "11.0.1";
        hash = "sha512-13W/GdWNzFAUyXkM35ExQNAJ7XzKpCIR9ce1WWasLpJl6Z9lL/uodV0fSNQCRt2TTedJC9ZG977JFQY0rDnGqg==";
      })
    ];
    linux-musl-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-musl-x64";
        version = "11.0.1";
        hash = "sha512-hP6Rr/28LASl2/Joi6xaOD9jprGwuu7d2Hleq+FhJosoYiHOtP0y9ahD9GzurNBbfeo4LulTyDpuF88vVlwQKw==";
      })
      (fetchNupkg {
        pname = "runtime.linux-musl-x64.Microsoft.DotNet.ILCompiler";
        version = "11.0.1";
        hash = "sha512-U6r9fTbUQ7aZaQJLt4F8VXRbotgcexN3pN5fCwyJoM/4IKFWQnAuDHfFUkGTmoHrUE1nsEKMk7RK/IalN4i2Qg==";
      })
    ];
    osx-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.osx-arm64";
        version = "11.0.1";
        hash = "sha512-BQKCmtMr/Yn5s4fOFr28gARSGDC5Ii+2jaoQYPjC9oKPyQu5eSTk4XePKhL0gAOOz5J/8qveIlipJA5TGJXf6Q==";
      })
      (fetchNupkg {
        pname = "runtime.osx-arm64.Microsoft.DotNet.ILCompiler";
        version = "11.0.1";
        hash = "sha512-H4hNs26Hbllx0r+I4g5fvl5qKG7HNJJn3Oju9loeHwEX9nkmmY5bgdjQfJkNSGDqK3ADkc38DVSUY64TXeqSjA==";
      })
    ];
    osx-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.osx-x64";
        version = "11.0.1";
        hash = "sha512-HfLyXkBfk9OxarQQ7DGoaK+shX/un3lUus2N2ITW6iFhJj66EDeJwfvqWMCTcnqFHjLY4kGaMHnWf7R1xkodGg==";
      })
      (fetchNupkg {
        pname = "runtime.osx-x64.Microsoft.DotNet.ILCompiler";
        version = "11.0.1";
        hash = "sha512-76mA9vC0X2hMBPSVLG4fbalODNOowzWxruHBPulEpSv8ZMFeuLtqRF4bT95Un8E4RPsvHr66oJ33U6R2Pz9ZXA==";
      })
    ];
    win-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.win-arm64";
        version = "11.0.1";
        hash = "sha512-kvk/usoCS6kw0R5Y5tRCds9DhZ0L/heQ+GrZcT6Uk79lrgcY7iNgqZdGdn9tqPEhmcvs6RzSyCKCBSGXLqIW/w==";
      })
      (fetchNupkg {
        pname = "runtime.win-arm64.Microsoft.DotNet.ILCompiler";
        version = "11.0.1";
        hash = "sha512-kVYfMh+3Npa2KuGLogh447Z9Qi+AGWfIaprw2IpSYMdmmaTOcFSxYG6CB4JeT8AakRGVLAdZaJs21Mpxe1nIFw==";
      })
    ];
    win-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.win-x64";
        version = "11.0.1";
        hash = "sha512-wGjxw+uoFS5FgTg1LhcqM/PdlHpRr9ZXOCf+qBbiRr8FW29/lE9EHym/9gFWjCDmRoLPCWkyG66t4d/ik1Qx/g==";
      })
      (fetchNupkg {
        pname = "runtime.win-x64.Microsoft.DotNet.ILCompiler";
        version = "11.0.1";
        hash = "sha512-iqlB2YKpL5Chnis/spG4MIRlk/4Zgr9umXZjf3U0MvVZZdcB5YDr+AeqA0KpwIMyq3RZkSoXQksX+4K+MzWcuQ==";
      })
    ];
    win-x86 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.win-x86";
        version = "11.0.1";
        hash = "sha512-JJjD0Rw0I5RESWw2uWp1jXvpXSlUFDjOEck0oZfqcaK+HrqT78pN0wSYBjxwY37iDbLMLDmSLUTA4wq5lVToDA==";
      })
    ];
  };

  targetPackages = {
    linux-arm = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-arm";
        version = "11.0.1";
        hash = "sha512-ZcW6T2U03VjW4fA0hUCFENtWgemoOogp86ukA1JhJa5mnTxc1tepKIYTGwUU9cidFXBTFVSJyAWLMpz4L5EA5g==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-arm";
        version = "11.0.1";
        hash = "sha512-WasLAx2kR53sEB8CYCKHCvJkIYJW2mvSAxWUo1hNfB7OP1vsjECPsYMvndB5WEbtjjlI/toSti833clraDHRRg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-arm";
        version = "11.0.1";
        hash = "sha512-1xN5sanQFZPluLKAe0T3XZgPKlAx8rDkBWvPJ51ZeWlAyXyiLNc7WBzCo7Au7tzaDl9j0V/FglPCH/Yy8xYdzQ==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm.Microsoft.NETCore.DotNetAppHost";
        version = "11.0.1";
        hash = "sha512-5K5l5ygeBBAgdsDDHI28LGpfya3VjppTUiRaIKDeBIkkzS3AZXjpxK+CGlZYC5cWfpi2G3c6bF+50c5xxqtEKw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-arm";
        version = "11.0.1";
        hash = "sha512-EOvIwxLaVaFRbJntKCxPXX6xsJAm2cAT7FS384YgLRmPWZFrZt2NOpTYeRT5OD4kMcScbOoivg81Y6SCYqacPA==";
      })
    ];
    linux-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-arm64";
        version = "11.0.1";
        hash = "sha512-Q4YL/fR3wj/rk6CLC116whGI2Zf1AJWMiLFozDTeMFEoLyxtD7Eqp8ZcU/x3gHKYmDy3o0mKFQM79BKtNitRPg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-arm64";
        version = "11.0.1";
        hash = "sha512-bovgcXYmtzN0dBWHdb9xnMZTOFwJbok7HwKdsM1Va1lOCb+gWVyb9j7h67sRkEtLqNlzZLRBCYL/X9Bc16dJCQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-arm64";
        version = "11.0.1";
        hash = "sha512-IzeXx3rq6VmBIJauijqm9JOBZax1qeBktBfRej/JNFRyvC6tcrjUQMDgZqrRmereQguIAmkBg3pGfuFkuuRyuA==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm64.Microsoft.NETCore.DotNetAppHost";
        version = "11.0.1";
        hash = "sha512-lcqsyuCyst6vuQC6Lpn0YfFxt0s35ClD2zSw1D4wy/0US7jNQCJzZVp8kP+MQyht2N8zSXkCsVTYnQ+6y8rnow==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-arm64";
        version = "11.0.1";
        hash = "sha512-ATW6QTFyXZ3N4IIMmyxrLfVWK+ZQUwvlS5yHEuje8rLmgw5GuWlxJzovcmCI98Qjq09Fk9gCYnk4wH/gSlNT2A==";
      })
    ];
    linux-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-x64";
        version = "11.0.1";
        hash = "sha512-mtRf78HKmXGm+hmrNHjFHpUgqWtWi1pegoC+IH8Cj5bX3VpyNDUFtxpbIwuqQ4iVQGCwUa5NR1cv7lJiyFGsIA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-x64";
        version = "11.0.1";
        hash = "sha512-VpQsMA90ZXQsgOBeftO6B8jn8iST0q+35441J3j774vbURa4zmcYkHa9qnJ4mCjC8qEgc4tlb1hDkQL+lAhGYw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-x64";
        version = "11.0.1";
        hash = "sha512-8uzOfy42SCJJ36mNqCKNV8gyaf7Pzi/IfnAmIKaYfTnpbsw/3i5j2XTX/xO28A57xkuKrd4L5iYnR0EALJ4tMg==";
      })
      (fetchNupkg {
        pname = "runtime.linux-x64.Microsoft.NETCore.DotNetAppHost";
        version = "11.0.1";
        hash = "sha512-NK9J6QoaUnMq4GhRGAymgam2sKkE7fj0VDAjnCmlWH+5P69UkEffHRnAQOZP8FNyo0TRHkv3xl/7vBrvlFdCxg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-x64";
        version = "11.0.1";
        hash = "sha512-Z7Ed0aRuvTvRfwerSUwLsdIl94gUEOs2YnmYaU5KcpLJ3yXYfs4JBej2FgRNpDFGgg2IwyyEA5H7SYv6gKKAYw==";
      })
    ];
    linux-musl-arm = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-musl-arm";
        version = "11.0.1";
        hash = "sha512-mW5RmUnWOMA9FTpWX1vQe+3YQogqJ+5fJjTCkiiSzn23Y3y6FcFxWl1MI5u2YraXgs6UTajo1fQJx0HbbQT2NQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-musl-arm";
        version = "11.0.1";
        hash = "sha512-wHB+DMXErjMeiUv3wJ7IgqwGNVfuZjiIhhcSfCsP4g13HF0xkmuk5xcdfRUQaA5YKC1qznGEMD87RgC8x2QxXg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-musl-arm";
        version = "11.0.1";
        hash = "sha512-PMghNz9YH8/ig/iuJc9/BeQQ7c5mLidAd4uK/eP3Ssgsz8zBAuiaMXPyT2xbu+95taUbqXI23DN9vyt2EAm+Lw==";
      })
      (fetchNupkg {
        pname = "runtime.linux-musl-arm.Microsoft.NETCore.DotNetAppHost";
        version = "11.0.1";
        hash = "sha512-crXz4jumP8+WknBxb7vm4xy5fMthyq954L4qgO6mtsGeK1OpSS5odEWkGzx9SHvouRjUbO0DtN9AP3cSn+/jbA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-musl-arm";
        version = "11.0.1";
        hash = "sha512-I0GQAwWyeaT9MChXuOtG4IozrHA0gV+oZ7aObkSZnyIAbxziVkHcAsTH/3DTRcGXpsC8dXjuBvBuKwl8GHH2XQ==";
      })
    ];
    linux-musl-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-musl-arm64";
        version = "11.0.1";
        hash = "sha512-d1vHyAjH/GdqDm1BDy5c9J4q0D6KSWepUov/0J5oWL/+JY21NGyYFMPwNt2TDRoaAwo8M5vAWvyXysA86q8ENw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-musl-arm64";
        version = "11.0.1";
        hash = "sha512-3Q1zS59f1hAbWAunreTysm6yBV8IdKIZSmpNrbiNk9zwCJxchwHcB2abQpV8wk+Vk0R9kJM1LwRm57yK/aXT7Q==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-musl-arm64";
        version = "11.0.1";
        hash = "sha512-Ov/t5JHAL+XkSq8RZ7hal/9IcE8Sd7KyB+9SpVbr0dm8IukmxnQrWpHl5fp9RnyjkIWJzRBV1UuSn1/VRW98vA==";
      })
      (fetchNupkg {
        pname = "runtime.linux-musl-arm64.Microsoft.NETCore.DotNetAppHost";
        version = "11.0.1";
        hash = "sha512-OuS1yvuFCz5qDEmAIFlJ7cJ+0Xi72mOpfi4mER1w0fD8s7eqURSEPr5m8AL0IBKej/54KT3iKcriP/N3NQSh4Q==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-musl-arm64";
        version = "11.0.1";
        hash = "sha512-aNk9ij75h+DRNSZZJNMrBDugc8EtHH34T6XbKUKSn7YryITZUYrszLCGrZKiRBASpNjYNwGjGSzB8VousByMlw==";
      })
    ];
    linux-musl-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-musl-x64";
        version = "11.0.1";
        hash = "sha512-is6sWk0ZHkm7aM1N4D65bQqYiOVmFidzpgxAJFM4zlwhXgN3wew5yIjrXU5WoeC1nVwR6MKrzowKC6px+YgZjg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-musl-x64";
        version = "11.0.1";
        hash = "sha512-nvBTBi/mKQyW+q8cku1RvLAoAj8EHBevfb2j++GXr5DaozI/F1b72hwGNus4Qdk69aO884FeOu1ZO6/oXDkYyQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-musl-x64";
        version = "11.0.1";
        hash = "sha512-x3kL/rfOxOEva3u8ZjHBzzaNVP42EOh3cRfh16D1qG6hmYm0K23Q6xpQQWVKleKq1zhzvNa1VoYzGp88AatdhA==";
      })
      (fetchNupkg {
        pname = "runtime.linux-musl-x64.Microsoft.NETCore.DotNetAppHost";
        version = "11.0.1";
        hash = "sha512-NgIL/D/TDLtzX9c1QIg4ks6s0qtlDHUAR5Fxb0+/+KSUuNX9lpxWXCIU7ctXa7TKtc8zep7JAoEmwfxhYyMQAg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-musl-x64";
        version = "11.0.1";
        hash = "sha512-QVZAslahrpEyleonm9yDWlX46ShzZgzPwUJnLbt1OiEGHzTwVWTx0ESfHody+CGmqk3D/86jhjwgdlhhjXnd2w==";
      })
    ];
    osx-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.osx-arm64";
        version = "11.0.1";
        hash = "sha512-ti+01KipnrEWeWCHjQEDtnuOwZBRgRVI+CRPkN7mpMEU2VCvWrf7KYQEzVjqlbHwlnZkyPmGq+qRsxxlEmbBsA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.osx-arm64";
        version = "11.0.1";
        hash = "sha512-1NhYu+9pwj+qff54k5ITl4CwvzPnZs/QR3P31nSD4HvzNjuKDrWCohF3E5eiiy0i8qUlgL1/FVOcFr5C0POyPA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.osx-arm64";
        version = "11.0.1";
        hash = "sha512-wJAo4mEIGGiCo1k5HpLHLtpcwyBm+P63HT/EdXMJBegIZjBG0+vjISNqGjc6NipKvi4VH9F0Y2Eh1wOYO56bVA==";
      })
      (fetchNupkg {
        pname = "runtime.osx-arm64.Microsoft.NETCore.DotNetAppHost";
        version = "11.0.1";
        hash = "sha512-/gXDiqvJCFuNXo10kKgt3YvM/lG5TxmlHtPXHpN3gQGjMnv99G2/UgqxdSnZgn5dugev/49klZYSOY7wBbIGwQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.osx-arm64";
        version = "11.0.1";
        hash = "sha512-jP4y9xFvFG+frMEw/eiC5qUJ2l5aUo8fQHBrkgNkiNczIpFTRUt3D3QuU3iR4R1VQphd7EWIqHvwTgL+hKJbcQ==";
      })
    ];
    osx-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.osx-x64";
        version = "11.0.1";
        hash = "sha512-Nk2OeA3MnLQw1u09EL5oiyDYGk10Ed1jhdIuWVDg2y3SHQcMNj42+ELwtyGhFMCXTr3XCVOClpUZiE8g4GZyzw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.osx-x64";
        version = "11.0.1";
        hash = "sha512-6/yVvLdrU9SJFW4hHDWb/WJsZFc4TIBuZT4VbsN2OcHJMaIRM/06/yeDLD4riVDufcl4tKN/vUgq6l91mNrvgg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.osx-x64";
        version = "11.0.1";
        hash = "sha512-A64eoZrquFbzUXhZj6WmoCopECf2nvZAfZYUsLSzXsUQN3S1BkG5xNFlo5qOVDfevibtRJUXOIrDlI+X+yf6cg==";
      })
      (fetchNupkg {
        pname = "runtime.osx-x64.Microsoft.NETCore.DotNetAppHost";
        version = "11.0.1";
        hash = "sha512-0D7qm1k7FcPWBgaA5bEilQ1+S0mashfaanrhw5bo3Urceku3qrH1kF2kquJKm4L14qBxq00nrn2VwrbBKsZTsQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.osx-x64";
        version = "11.0.1";
        hash = "sha512-2Sdnxpjjjve6vOcRG0GTeazGJgVXLGLAwZ7ptSwuDH8wHRIh5Gyqx/RaSqKgLM6VmPDVcQWx+lsjd0dPjXqeFQ==";
      })
    ];
    win-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.win-arm64";
        version = "11.0.1";
        hash = "sha512-KtrA7LKMIu6I/FDyVWSV9VCvfEBqf/sVujD/9M9ovvTo/MzSpYTS3X8Twr10fZ5I/MqzhsRW4Q1IaPkmrZUm/A==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.win-arm64";
        version = "11.0.1";
        hash = "sha512-qM9Y+S9p8bVxpwVUX+9c2TLozO+CXoZwtfyJMJF0E9MaBtn/BOr9TfAug7IhpNKYutZGKQwCUBRFnNCYXqy/mA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.win-arm64";
        version = "11.0.1";
        hash = "sha512-neqoD+P7vARL5GLFWntG6M0E0vS5G2mDiqEa4dsqS8HAa36lDusddor7BUBmh7kYqKNYWuujIrE0b87ZpgEVgg==";
      })
      (fetchNupkg {
        pname = "runtime.win-arm64.Microsoft.NETCore.DotNetAppHost";
        version = "11.0.1";
        hash = "sha512-sgd6zF29Uy+mi4wiPU+jV8R/wu8zIQbkFxqkn18W+YijpUBgcLZRHnSwm0JMBo5Z0wyJqd++4DiD/h3CZ16t6Q==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.win-arm64";
        version = "11.0.1";
        hash = "sha512-n6/zLX2kEKNRCIIBPvhkeU49EJcnFduhavkuQ7QRdHuvUqzxZQ37yYKzxJmg+RdK4U/vkHlimkTdN+wPCpShNQ==";
      })
    ];
    win-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.win-x64";
        version = "11.0.1";
        hash = "sha512-Lotd8/apE3qjbkdgRyw13TnHyAywFjFBeP4XP7IbOKuHHf2QV/GbIO9kS/32xkmQPazG8zo8byrz2ujf/5inbA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.win-x64";
        version = "11.0.1";
        hash = "sha512-/6II0JmwhmvrZANSajv+W8HmhJF5v5qMLTda9C5r1LlqhXsTQOE2uwq4huy3unq0Ajd0aNU4f69P2WHv542RJA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.win-x64";
        version = "11.0.1";
        hash = "sha512-Bir5oUVW84E4sk1Z0EMTHeqXs2qlxw4NDk8mgr7poKXZkP45z33bK4rR5q+RG3HHL3XDjT18GfjhgWtYgZvVQQ==";
      })
      (fetchNupkg {
        pname = "runtime.win-x64.Microsoft.NETCore.DotNetAppHost";
        version = "11.0.1";
        hash = "sha512-xwgxiMEBx41aua6o743ti9Cq43Ep2Fx7cEik8JtSj3SUfQ2SIz46UPn2orVkZqrXKQ7hOa13wi3+VGrWk3dMDw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.win-x64";
        version = "11.0.1";
        hash = "sha512-K+K1Q6EI7IOUdSFPJM67S4M+4F18fgzgLvaX3LILmW+5s+mWz+XLKl6+Yamo+DyvZCSgNm/4U+p1lI1e914eCg==";
      })
    ];
    win-x86 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.win-x86";
        version = "11.0.1";
        hash = "sha512-/tVxlfRrsj4UTG94G1O3A8OreTRnWlPJZUEX8wNYORIW+GPGbDdSiakrMNkqqJJ7PO1VBVXIPn5GjaKpYZfrGQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.win-x86";
        version = "11.0.1";
        hash = "sha512-R7jDwQujZMaohe+gAQOQVFox+Jr4uYMZxmkjeoIEQswTq2wmsJntD9dIyQR53rI6ieNUYbH3RP0hemp5ZdPo6A==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.win-x86";
        version = "11.0.1";
        hash = "sha512-7Sy+Z+d05oiw3xXf6Yj2FMuRfFiA1iks9CyTDe62O8NfpSGa4dT0rfWpvZJW8eLniTNuuhOk1gNgCuJg36nBKQ==";
      })
      (fetchNupkg {
        pname = "runtime.win-x86.Microsoft.NETCore.DotNetAppHost";
        version = "11.0.1";
        hash = "sha512-1CL2a2QP1/91KT6Uu9mF9IDW7Rf1ToQpEJo5tXHzcHLAxFLJEkouhiCHdA8OspIOCz1wfr6GNWWgNX7qLRd1ng==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.win-x86";
        version = "11.0.1";
        hash = "sha512-PKs6fos3sQqul+dkyI45EjXZP4T+WMcCOS01JGfeoOUvrFNBAx6DsXbIPQh13hQGGeMIgWmXG/tPrLUoPeByzA==";
      })
    ];
  };

in
rec {
  release_11_0 = "11.0.1";

  aspnetcore_11_0 = buildAspNetCore {
    version = "11.0.1";
    srcs = {
      linux-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.1/aspnetcore-runtime-11.0.1-linux-arm.tar.gz";
        hash = "sha512-lGkT9vCA4aN31iBVB7ANJhA5hueE9GNt3Ez2izOHBe1Dd9gnpRXT7HR5AswHdbXJp7wU25Kiq9MGeMlVXA812g==";
      };
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.1/aspnetcore-runtime-11.0.1-linux-arm64.tar.gz";
        hash = "sha512-brMDIMLf7tkR8EIb3ebTO59q4bF28pa954kyMWZE+wnzI1+LCQkQ6W+UOFGjgIn/Ar7tf7iPW+C/+qFzQdulTA==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.1/aspnetcore-runtime-11.0.1-linux-x64.tar.gz";
        hash = "sha512-3QIJJH1NBQLnKkGkvuhGbreODCaE2f4kfBy2QD2fbwH7KJFppm18tKwm8KyguIuYcgQni1utpiBmQ51VNLhR6Q==";
      };
      linux-musl-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.1/aspnetcore-runtime-11.0.1-linux-musl-arm.tar.gz";
        hash = "sha512-qKdWgOkMijkMZ57CKXOmImRMNj1XKXuyAwCTlQToAJwNp4EFMftgNRfX1NRhWZIyhd7QY1ZWENL8ZNLdftQWKA==";
      };
      linux-musl-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.1/aspnetcore-runtime-11.0.1-linux-musl-arm64.tar.gz";
        hash = "sha512-2PWtXoY//fr6RX77aO3sCXCVdcdTQDF9O0xOOOBSQ/J8tA7atPlJq8K8nyvD+PmzumzjgjrJaxOopovFlqKzyg==";
      };
      linux-musl-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.1/aspnetcore-runtime-11.0.1-linux-musl-x64.tar.gz";
        hash = "sha512-PZZgzAAfgQq5NpzbjaG4GEk4RohcGPtwNm3BL+/63aRo74hDQxq3EjGSYXWR8LvSQM61WyJ4g5GvyMHW3LXAbw==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.1/aspnetcore-runtime-11.0.1-osx-arm64.tar.gz";
        hash = "sha512-1jT2v9Ic8p1oLZSzH0YfxoVpfIOUC+dk1dN91ntIy6EYvD3A0JNFwwj/cqanjAzR6rsyZMfpj1mQ4UriOgca1g==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.1/aspnetcore-runtime-11.0.1-osx-x64.tar.gz";
        hash = "sha512-/PZaYmOxzJgZQ+3qFOaJyHnyUYwdBkA0RNM5CqYjGXjSiuBd5b64tYFEjwOt1am4AUAHQJc3FO85cLH6zZmZLA==";
      };
      win-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.1/aspnetcore-runtime-11.0.1-win-arm64.tar.gz";
        hash = "sha512-BidaItNOByKEHXHDn4wYgEd5kGeay+sAnkn5zF/+IIxH2mh2pL+AknBaEv7ae6Fs3NHMB9W0m8qG7JpiDdzFJw==";
      };
      win-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.1/aspnetcore-runtime-11.0.1-win-x64.tar.gz";
        hash = "sha512-86Em/MNTDxA5ivRL6ISYmStCKsm8pceXFuOszSbZPLbM+oRI0ntXfy80zhyFjOcoLMzSaXRaviZ6JCIgBBFdEg==";
      };
      win-x86 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/11.0.1/aspnetcore-runtime-11.0.1-win-x86.tar.gz";
        hash = "sha512-2GzDUnxsjoVf1z4ETgqvaL7V3RUsZoorAKfh142ygvBCeKoQ9RmE49gPX2Y0Uvizj//HDADD68k2lmTavEkrKQ==";
      };
    };
  };

  runtime_11_0 = buildNetRuntime {
    version = "11.0.1";
    srcs = {
      linux-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.1/dotnet-runtime-11.0.1-linux-arm.tar.gz";
        hash = "sha512-2RjtbokcHY+uPEM0Ca4hNuQEUThwV/qWz3Jbd8E7xF1UtPO/8SQ6sMb41q+0FI7i4SvF2sJM6QTwrnHhtGjyRw==";
      };
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.1/dotnet-runtime-11.0.1-linux-arm64.tar.gz";
        hash = "sha512-pfse09hBD1jhvHYSkg20wmvnmeOQgoOnEhihfXgt4WUtb1XaLkFiCGGOX1YBJujt9LIpgIdSJsRt9RsqFk1tlQ==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.1/dotnet-runtime-11.0.1-linux-x64.tar.gz";
        hash = "sha512-n6uaWFyvO2czhgNAPpunZvqIbaUbG/bdtz+rGk1DXe++6Z92BAX8k/bI+CSpHJ4PLVHYyWXbAy6zd555I8WufQ==";
      };
      linux-musl-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.1/dotnet-runtime-11.0.1-linux-musl-arm.tar.gz";
        hash = "sha512-qK1YgNwMEdI/hDARldd2Ov+otIBLll61dNmwZp3DZTA9VexPVPWVMTK8EMOjwRqnaoOxfrJja3Q8Ytc3E3KbBQ==";
      };
      linux-musl-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.1/dotnet-runtime-11.0.1-linux-musl-arm64.tar.gz";
        hash = "sha512-Y5IJS77oMIQBz9UjpQ67kObcFymtHliuMKmPENcmoSzGK5/odQgFsYe0qgBdLEy0gnCyii4CIMOhnLzzSm9nIQ==";
      };
      linux-musl-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.1/dotnet-runtime-11.0.1-linux-musl-x64.tar.gz";
        hash = "sha512-dhkd0hl+1XyyNw9qR3Hk3wcQV8fpmrpiZkGaGq9+pmQzk0WNEWzHqNJ+ovKZVDLTWt4F1zq9G0+645lNKExpIA==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.1/dotnet-runtime-11.0.1-osx-arm64.tar.gz";
        hash = "sha512-6jujgdMxPvh/3Mjvv98q1fReDf7B0z5qeal4DQo/MAcXyPWKLY1bpv4c44R8M6eHQLmTdTRwpQWJXN/sswxpWg==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.1/dotnet-runtime-11.0.1-osx-x64.tar.gz";
        hash = "sha512-n5UQC3Zm0nCapLqzdGbTXhn7QVuha6z19abGpaQGyfBi4hlfWOtH36VD8Lftuq/0f4wFdVvZOfUJhbI38NfQ6w==";
      };
      win-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.1/dotnet-runtime-11.0.1-win-arm64.tar.gz";
        hash = "sha512-fwqDXajYVo7u5dooF6XbAHTk12agA83sN1IPhXfFZH5BB4QocXdjfGhbm5n/WRdkvXrfW9DfXA6eDGTV1MsJ5g==";
      };
      win-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.1/dotnet-runtime-11.0.1-win-x64.tar.gz";
        hash = "sha512-37z/FsAHPwUAKQEtuz6kxiqyvA9Q6uuKCY+nyZSlFNZQ8KiGvsrYGfVuKBZWQ7N4xL0WJa+2ilxhSwcbrq27iA==";
      };
      win-x86 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/11.0.1/dotnet-runtime-11.0.1-win-x86.tar.gz";
        hash = "sha512-TPCngPrgjif+QsRR4kuG2wGwKQ15wdDXyhpUOkHABBq46STwfbyS+niUx21s0+fTqhaJqDTJG+xoYGK5+PbvmQ==";
      };
    };
  };

  sdk_11_0_1xx = buildNetSdk {
    version = "11.0.101";
    srcs = {
      linux-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.101/dotnet-sdk-11.0.101-linux-arm.tar.gz";
        hash = "sha512-6DMkBF78BVdR2XWA5daY/rlU68jvDCtHST8piCAIgcEfXVx3y6FliceNEIkhLkjXvogho+cohvnyVhCc4BCInQ==";
      };
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.101/dotnet-sdk-11.0.101-linux-arm64.tar.gz";
        hash = "sha512-y40jUs1yns/b933w9PzTUwSRO/SmrURsB6g7iBkKUeyVpkM3LeylHl1a4kp+U580fa77f4s6INr3yE19aEfefg==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.101/dotnet-sdk-11.0.101-linux-x64.tar.gz";
        hash = "sha512-KVwO+EArxEVXr8o+xQKq5c/w/TsDEeOqYXsVsE1TRr7AOQEsEJ/CfxFqtNsrlvOvCEbXKzjfxf19GqLA/C1sBg==";
      };
      linux-musl-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.101/dotnet-sdk-11.0.101-linux-musl-arm.tar.gz";
        hash = "sha512-NlvIHb0ssSWKf92kydTQUfdyR4Le5CnEat1pGCJWSjJ0ASeCPOmkbRQHHQEus4AFoohsU/oU7pY86ENzT5+x8Q==";
      };
      linux-musl-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.101/dotnet-sdk-11.0.101-linux-musl-arm64.tar.gz";
        hash = "sha512-nx4zztoaTWPXAtoXHhxNsfv6qifwYD0tRrr1ZEVe/YZIBtLl3GN2U/RMH+PpFC4l/yTDDzqBG0C6QyTgEjmR3w==";
      };
      linux-musl-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.101/dotnet-sdk-11.0.101-linux-musl-x64.tar.gz";
        hash = "sha512-iu2OydVk15azulLJGslk6Et3tiyrVnnkOWycVMUde8OdFDwNhDWDgzM3I5C/+bGwBGAXEkdY+ZCbXzXqyMu/cA==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.101/dotnet-sdk-11.0.101-osx-arm64.tar.gz";
        hash = "sha512-FxV/VjB98GiPbJ/A0e95BCiLfGG2GgXHzQRgVqoiumQhq0svjdmtW6unpCkugPSpLg8CjGxXti1oU9KFtf370Q==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.101/dotnet-sdk-11.0.101-osx-x64.tar.gz";
        hash = "sha512-DMKtBOH2exfygMnLW3uze68xD5IkbuTxk3gElz8sK4gKQZild3MxyDzVZSIwI9n4LEQL/ZTbWZzsnXUG9hJj6A==";
      };
      win-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.101/dotnet-sdk-11.0.101-win-arm64.tar.gz";
        hash = "sha512-S9XMR3jLTx+bDj+wyaSeb/KRLnTkO0ZkZTUt5ie1ILeKuAVIAmOd5+k8gI0Q1W0bSX7HzgHrPhbVov6RagjKOg==";
      };
      win-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.101/dotnet-sdk-11.0.101-win-x64.tar.gz";
        hash = "sha512-QvM9A9gRDtU4v5XkB53TwiMMzWv0V++Xrrcuv1VpBRsCWxi+vp8T5NwEvXkctIB4EwG9+IJ0ykABft1XoowqIg==";
      };
      win-x86 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/11.0.101/dotnet-sdk-11.0.101-win-x86.tar.gz";
        hash = "sha512-v91aq7jOf9iLKuMv9FNh/uxBSnMGlgTzHeXW7f9z2AT3Ku7wX/FMN89mPV97BwHTuQTfUrktHrU0HUqViPqC3g==";
      };
    };
    inherit commonPackages hostPackages targetPackages;
    runtime = runtime_11_0;
    aspnetcore = aspnetcore_11_0;
  };

  sdk_11_0 = sdk_11_0_1xx;
}
