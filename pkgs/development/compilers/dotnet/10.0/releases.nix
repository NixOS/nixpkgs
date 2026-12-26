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
      pname = "Microsoft.AspNetCore.App.Ref";
      version = "10.0.16";
      hash = "sha512-rmDeWxsb2OQX0CIfeXL5cOalx/+F/PoqXWYSSabTw2vxu7vyjNtykv8HG/hijUUnfBGsGN3DZTx3MJ3Xbd92UQ==";
    })
    (fetchNupkg {
      pname = "Microsoft.AspNetCore.App.Internal.Assets";
      version = "10.0.16";
      hash = "sha512-ZYvfLCnjD8o1bPnQYMkDh7WjZjwVMGUOIy19740OP3fev/fE5FCyHm0ZWVpvIU8YvNdcTtRvX+KVJpxOvRry0Q==";
    })
    (fetchNupkg {
      pname = "Microsoft.NETCore.DotNetAppHost";
      version = "10.0.16";
      hash = "sha512-qKo0wKfJfdVAs1OameU3OldgpD0hIKxjDZMJaoG7g7CBe3McTvHR5CvrIW/UR4b6ZwPvQBfK8UH/9EMXxlbyXQ==";
    })
    (fetchNupkg {
      pname = "Microsoft.NETCore.App.Ref";
      version = "10.0.16";
      hash = "sha512-gVSGLyRMhdayfRvriGy6DGbdVdc3Bq9wMxCfPglAB61BrU37o6bMCOU1W7BE2Dx+waK9oQ/GLXG9fTx/WtK1YA==";
    })
    (fetchNupkg {
      pname = "Microsoft.DotNet.ILCompiler";
      version = "10.0.16";
      hash = "sha512-9IOis59P2OpV3aM+Yb2OI0nCQyKpftpaTWrQ26ycZlOoQ7meLGBka4sSYCVvkWo79arW4mH1kYF5H8706Qsgig==";
    })
    (fetchNupkg {
      pname = "Microsoft.NET.ILLink.Tasks";
      version = "10.0.16";
      hash = "sha512-sgI8rcPxXLAOOISqIU+dkepnoIcblXM8JztjDEeXauzBYU5Ca3oKxPOezZqad/QmGrjFhS5DC42rNiasjOB8qg==";
    })
  ];

  hostPackages = {
    linux-riscv64 = [ ];
    linux-arm = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-arm";
        version = "10.0.16";
        hash = "sha512-PZ8/cdHNz/n1V9QV9rhnelY4sEEgPFP6wD9SaOefd9e4nyekGMtrj+kA+qbGNsR97ZLrRw4Ovw8frrunpayN+Q==";
      })
    ];
    linux-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-arm64";
        version = "10.0.16";
        hash = "sha512-YpajRvU9UXiUMq8Vtf8s+6Z913uHVgR5q7Ngm+q2M5gyhd8ySOFWWlDzUzvz0uztbF9ZpEgjbB2vXqEFl0QF1A==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm64.Microsoft.DotNet.ILCompiler";
        version = "10.0.16";
        hash = "sha512-UbgI8auBnUFT0ZLl533W4uEp7Tj+qbq8jjTbm7u67mLJ8IpgMd5UYr09XU3BXmpDPH+pPbUsRmu/2oY93/l3oA==";
      })
    ];
    linux-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-x64";
        version = "10.0.16";
        hash = "sha512-zVP/IjjfRnrUylBPPpIPqXr72/+mT9iy84luNpSaa14PI91p3m2foFp8RRmaXOBXtYEkfX6eBi1c6CEHDJPoqg==";
      })
      (fetchNupkg {
        pname = "runtime.linux-x64.Microsoft.DotNet.ILCompiler";
        version = "10.0.16";
        hash = "sha512-gD7tR3X+QhcfeNQGfjtTrhb/qZlTu1hjABn8A6DW0L8QMEcaH+GK0/1o0kxvN2V6ZFUEaZZTfTVm+V9FXtc4SQ==";
      })
    ];
    linux-musl-arm = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-musl-arm";
        version = "10.0.16";
        hash = "sha512-dAiTv77MIZfWyInFOQADeCzsA+n7dQ2qT3WkNQZya9alLdQRg6uhVA6jpFINR0kPTFasiDx8NwYu/pd7pz8H1Q==";
      })
    ];
    linux-musl-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-musl-arm64";
        version = "10.0.16";
        hash = "sha512-nwRlClMcvijJThhGOM61BQjAGFudCxEXeFwhJbw7jDg5woOCLDwzsIWbsgOvuD23mS4CbOIjqfG7j3u8QxTFJw==";
      })
      (fetchNupkg {
        pname = "runtime.linux-musl-arm64.Microsoft.DotNet.ILCompiler";
        version = "10.0.16";
        hash = "sha512-kMC7O8kuOXuPp1nPnPHj7n9gUuX2H4Hgno64KmXktQ+5y6T2qiq8D+eudg9bl9pjGDVVZNDDp6ILowEGiPaciw==";
      })
    ];
    linux-musl-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.linux-musl-x64";
        version = "10.0.16";
        hash = "sha512-Y1Vj/1AVx/kfj/YNZ8w/TWYorb1WnNNuZwppJS8lmslO52atoEN2z6WcJwH6Uhv4lE2hoeNculAevASpWmh6/Q==";
      })
      (fetchNupkg {
        pname = "runtime.linux-musl-x64.Microsoft.DotNet.ILCompiler";
        version = "10.0.16";
        hash = "sha512-Vla0YQ3Bv8/akEUHd6CsbghPkYOIem16R3pNcw9g8Pktffit9cYDSAzsgmaGq2E412tQ63IAqq67Lgd22F5tCA==";
      })
    ];
    osx-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.osx-arm64";
        version = "10.0.16";
        hash = "sha512-Fk1dz3VgUn2zGK0ndvksVPcA6mxVcSt6NgZW+ktVhGzHNCRXVTCwqiC/t7u1O5MyRmWxszjlLYxVGfTGZYrqTA==";
      })
      (fetchNupkg {
        pname = "runtime.osx-arm64.Microsoft.DotNet.ILCompiler";
        version = "10.0.16";
        hash = "sha512-ypxnby5BpYWHj2CKBIwxRE+7kVzRJ8h05Tu45wqDbvK5KeeY8vRiHpl2vgBYldG4lvLw39WHaQxqutx0P4ZFhg==";
      })
    ];
    osx-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.osx-x64";
        version = "10.0.16";
        hash = "sha512-xZRxqOCjoT/i1nrGSzfxT3IlRN21fWoUurZt1GeIIy3U5zn9PQFkaAKewvwjhZiTzGXIVgIg7VP168OaHkEC7A==";
      })
      (fetchNupkg {
        pname = "runtime.osx-x64.Microsoft.DotNet.ILCompiler";
        version = "10.0.16";
        hash = "sha512-uDQt7eyrYFGlO5TGF0uDCU4YRFX0AEhpT6Tt4q0Tii26Fsq5vSm9h1CBFkUvfdbEnxSqqt8qVkZfqnxd9MbcIg==";
      })
    ];
    win-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.win-arm64";
        version = "10.0.16";
        hash = "sha512-HSVC5q3hFLixO43pnx+AQAIoTU6FqmCuU8HQq2Wbtq2BRQKM/2ZDJtnCnnE0Baib9QOi7NDCYQZ8su2mplNd0w==";
      })
      (fetchNupkg {
        pname = "runtime.win-arm64.Microsoft.DotNet.ILCompiler";
        version = "10.0.16";
        hash = "sha512-qXsOWuSApTcVmk+ujj+rXYjeiODEF6k5okY3SQagOziVQ46/b/9rvAHRV0bSTwpyZsUMb3uCMt65mIjELUwwEQ==";
      })
    ];
    win-x64 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.win-x64";
        version = "10.0.16";
        hash = "sha512-lSAh1rkG7XCdkigguuPSoJ1T9TBAaesgut9g1nWAGL3uA9VxnFCgxDyoMkmyqExsx+I/nDyIptMTpTun6FkFWA==";
      })
      (fetchNupkg {
        pname = "runtime.win-x64.Microsoft.DotNet.ILCompiler";
        version = "10.0.16";
        hash = "sha512-RY/nfkRjl1XrYQqd8yBH+UsQTHWFlOiZjcELwGRJIsHDV7wo9kYa2Vz4inLsNopHCK+QoHtCLNAQ2lm+RCGsxw==";
      })
    ];
    win-x86 = [
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Crossgen2.win-x86";
        version = "10.0.16";
        hash = "sha512-msr3BjjVJWKAf2kBxh5CbIbu16JwYGBw8O2N20T97mpi+wHe25c7JjF6P1z7Xndi89fheH6vd6m7GdGsaPG0DA==";
      })
    ];
  };

  targetPackages = {
    linux-riscv64 = [ ];
    linux-arm = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-arm";
        version = "10.0.16";
        hash = "sha512-Pint6spnbbhBrycGAJhxNLE3VSFaceu+YOIT8kB0xDr0jhiJx0bdt1ki55eBDE+vzhoktZZ9KQPG31SE7rAEjA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-arm";
        version = "10.0.16";
        hash = "sha512-H1ypHoIIfBfH+Ugk/JsjcXbd7nMQV/7mJ6cSJS+LFZpIQw3kW/w56aKwAIyXOlHCNNXdEmcd4iQlPxGNzxPsFQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-arm";
        version = "10.0.16";
        hash = "sha512-43tzfRN8SDfnZJDjwjOFg60c0GFikUv3t/MZ6BskyvavyQG94tdsEBor97aKTW7LziHVYRljrBcrf2SjRk2dRw==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm.Microsoft.NETCore.DotNetAppHost";
        version = "10.0.16";
        hash = "sha512-P12edCdRxGeOCqvp7v8jU7+099Ec/m5QrH0Q1Sb+DqKVT0sPIzlyjyW6HUdx9o78erLR2jkNOWrZf8wJUh8MUg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-arm";
        version = "10.0.16";
        hash = "sha512-S8KzfPgCqiLTyiM6LWxPRw0ijk+NCl1bTNW/WrD1S3mnvPdS0Dyzb/zYntzSZ1wSVKiumsGusKOi78Elt0YXoQ==";
      })
    ];
    linux-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-arm64";
        version = "10.0.16";
        hash = "sha512-sZ7AXd8Mmqe2jd1TYJRrV7EwCkfJc9ZUSEb0cDhoPjOB0uUYp+WDwk2WcmuXRECdqLCCcOYTaCyDtPLQ0M2kHQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-arm64";
        version = "10.0.16";
        hash = "sha512-0NGDIEI+AAHlKlw244p1nUcI6rWLaFbglVZ9qqcKxv8i4Glbzx9ZtombY0l5QOdjk62Kc9F8ZEkGCv55grjcQw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-arm64";
        version = "10.0.16";
        hash = "sha512-cgiZx57xAHt/kON/o+oMkTA3EmaOM2YUSFaE4ON8TSLtZSjgUPhj6WOHYxDVyICwWNv6e+4Og5rnqwvn8HJi+w==";
      })
      (fetchNupkg {
        pname = "runtime.linux-arm64.Microsoft.NETCore.DotNetAppHost";
        version = "10.0.16";
        hash = "sha512-vycjz267Mrv9huFS3B0+FNkpVEDJdL4j6Q25kFc47d2sWdD2pBI13v1VxYGmRC611ROH8OHsocpdrcYLQtHhyg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-arm64";
        version = "10.0.16";
        hash = "sha512-Y2LJhFoh2mdRW8uKe/1oZtdISZpG30rrT6+l6QBizOhCBuZRpS0iX1sx/Pyz6MA5CRoMymqWFgiNeI3LVa6bRg==";
      })
    ];
    linux-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-x64";
        version = "10.0.16";
        hash = "sha512-aYQgRmlPtWX4uyYzhEqVrPHYAg7qTAMphefrRtfB87cC2SekykSh4LY/gqiXHi/yUSkzFiKUxbgzcTR6m8OUXA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-x64";
        version = "10.0.16";
        hash = "sha512-EvWqpeBho5XLXDrTkxNO4T1op5wJi/cYjbPAKzVOlmAajPOzBMfHOFjyH2dk30FmqO1axFeUmLWhRe6mSY+2wg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-x64";
        version = "10.0.16";
        hash = "sha512-tFgexTt0OITzUFtP2Ay4s6AMxQ5BU25M4p7iP5ZVd3ePo7qRx5IbOCSFeWKh37iQaWslmVBAG/+xYOp9eqfRMA==";
      })
      (fetchNupkg {
        pname = "runtime.linux-x64.Microsoft.NETCore.DotNetAppHost";
        version = "10.0.16";
        hash = "sha512-g1wZ+6MDdjBYOUjFP7Ksbbe3OBhTUHvr+h2/eNBNJ1uRZDjvYfy1gUeSPqZoNoCiyZU+XUlQAB48IIh7Y4TM6Q==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-x64";
        version = "10.0.16";
        hash = "sha512-s1fknZyYUxLC5sh4GWzs+FeBEPz8vikI4qyw6hBPdKAGuzTDzl06ctF6TGAwuzqvARi9B6RU5EKGlzNE1EdPwA==";
      })
    ];
    linux-musl-arm = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-musl-arm";
        version = "10.0.16";
        hash = "sha512-uJnRsJCLWk1/mwDGu9mN9JwUQmRxRtP94+hcBBiFYkP46qarBLGob9OlLyA0emjJbcQ6V1fT0Z1/mKyxzwpFGw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-musl-arm";
        version = "10.0.16";
        hash = "sha512-PSqtCLSnSZDCyRyHogvjBC+zVtGfOsuFDaY7lRNSJE1TnqAKno3S+vj0wpBThUU/mhVMQ434vQ6Xm/PxcEjCpA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-musl-arm";
        version = "10.0.16";
        hash = "sha512-dWpUAjuYWxDNQ/U1Aw2opzf1Fg8LrVSq83vdFAWnmLaZX0HTYaxx7lNSE1GBL7NqgKuQU+ilGHuSGRGXLKceVw==";
      })
      (fetchNupkg {
        pname = "runtime.linux-musl-arm.Microsoft.NETCore.DotNetAppHost";
        version = "10.0.16";
        hash = "sha512-mLE60lVKsNhLutoJMA1s5EWuIRjyQCpHq10VvLMJlK3hU/AmtS0MBwBO6OIXnML/dnk3wu9lXdcZjQdQgZ62WQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-musl-arm";
        version = "10.0.16";
        hash = "sha512-bvZmDotc2jl4QNHgR5ixbNWjiNEv1MandXgW3IqhceIPTLu+mw61jLXdt7S9RoOeHbGNweITdTx32uU8G3r5nA==";
      })
    ];
    linux-musl-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-musl-arm64";
        version = "10.0.16";
        hash = "sha512-9qTJC+HTO9PK/QhdvmJMfFUwqLw2xLac/3EWw2E2W1Mcl3q2nJx1UHN0hJSaeXU4c7n2F+fnZcFdhodlm/+wMg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-musl-arm64";
        version = "10.0.16";
        hash = "sha512-YCTHLkrxOzh2+Ch3ki7fjb7wUHl5wrN6S2wyLUlFX/fnz/5EEEcbAr8njs+/c95GAFBjNzGHeFjumfEFZUbCnw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-musl-arm64";
        version = "10.0.16";
        hash = "sha512-HW2Try5xAUp0a/GnqntHiVWglOhqAmlCWxexuaZV7yaVqA4mE03d9GTgzrWWrCm2QVhU3F3M/1B88I/fdlYJMQ==";
      })
      (fetchNupkg {
        pname = "runtime.linux-musl-arm64.Microsoft.NETCore.DotNetAppHost";
        version = "10.0.16";
        hash = "sha512-iU6Wcy4FAcPZwyzFU5Rqby2u8hfQQyySEcwLZfuJfqFHYkM/tQsxp922YMHDIi8G5b7nYlzgKgC459DOt5Q4lw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-musl-arm64";
        version = "10.0.16";
        hash = "sha512-4xZc5kMkKSqf8/UlPU7n1DT5OKCt88jcufiTU0Y1fCafwQnw586toHCFBQ5y5GZXJoeaE9OxBcfJMD6QO95MKg==";
      })
    ];
    linux-musl-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.linux-musl-x64";
        version = "10.0.16";
        hash = "sha512-9mQcLh0bIar8PWew/xaiy2i4UViN3ab69yZM4RSRfRV52g1radaD4aVZCpwXfIRQx8i1vKVeKlYRi72YjjgOag==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.linux-musl-x64";
        version = "10.0.16";
        hash = "sha512-ai/8yFLjor3OCYr7yV21SlrSAO/pG7lUIBFP84aeufWS3AzapNdJef1XiAXuYo6VGJz6/lzjWZfzOrgCzQVFDg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.linux-musl-x64";
        version = "10.0.16";
        hash = "sha512-pSPl40F+X7qbXFlxYen67IfZzSt6LA2lOE4Qm7cjz5eWtjPpCx5fmFyeVpLRQNga4YIr51xzmi3bQp3nktv3tg==";
      })
      (fetchNupkg {
        pname = "runtime.linux-musl-x64.Microsoft.NETCore.DotNetAppHost";
        version = "10.0.16";
        hash = "sha512-mOLasCaQ5jagTxcl8mvz9lAk5hLUSbeNmUDvfrWgLYNRNDWI7SgLD99rgWU8y2kKk6r1854qVniwtGLb3gUzlw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.linux-musl-x64";
        version = "10.0.16";
        hash = "sha512-Kt3jQl5X9NgaUpR3KAyovReC5oFqaRCeQxQcwoXnJI0v/+anhdYFTLM1FCEj07RJU6rYjlST4z8wZvolT3usSA==";
      })
    ];
    osx-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.osx-arm64";
        version = "10.0.16";
        hash = "sha512-WXhhzZPSrGuhG5VC8Lplft4iJ6qT2Pbc+ohij/nYwEkFKHU2eV9pwjXxwxEc0X45ZsN2pX44BNJzaXwZY9zYEQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.osx-arm64";
        version = "10.0.16";
        hash = "sha512-xRj/fvYazGsnjnSfp9rx1xus/cL2rXuCofUZejklymOFftV9YzowWzmf3K/8i1LQqLY6DpIs6JnKNqwt93O3qg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.osx-arm64";
        version = "10.0.16";
        hash = "sha512-zdQgoEF81lBuXQgXSptvLOsRXzdI9PEutv8uFX42NzilKP/Yaug+r20uA1CbrECxwZ/wMwhi6UdZ171cyhlnMg==";
      })
      (fetchNupkg {
        pname = "runtime.osx-arm64.Microsoft.NETCore.DotNetAppHost";
        version = "10.0.16";
        hash = "sha512-6mT1n1O8KdEJR0H6muhWfE+ZDNPBUX3O9qARm9+9kMkB9RhNurMxu2pO9iRQQLCnmk0P3jgWDIZ9+4jDBGZ0Ag==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.osx-arm64";
        version = "10.0.16";
        hash = "sha512-KSLwghtOJG31E2/qwqFCliqKob5G5b5bRHlIBBu0xku2j0hN2WzyMsRmVZBXk54kIOHppaiRaopIRHw683ZSgg==";
      })
    ];
    osx-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.osx-x64";
        version = "10.0.16";
        hash = "sha512-PBdkUXFLPuj0kzAMGpHtYBQu2+6+Qe49oOTftD60H3F5VYjlekP02A2PQQxp8YSsRaggepdZ2Is77uAnkavumw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.osx-x64";
        version = "10.0.16";
        hash = "sha512-RM80CDHPiB5tY0ztKq7h9W7KaXHHvNu/8mUJx7QeaKJNzS+mSAAIINMEZzFS2D2WHOgQrE2wo+axg6onvU3KxQ==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.osx-x64";
        version = "10.0.16";
        hash = "sha512-xcuTfh9kXM/MKKrAVoC82w+ZykAc1NzIxb+e1lWvXmA0NvnXKeVXgaOagm78nj92vwyiQ4LVNwqZm427hLoegg==";
      })
      (fetchNupkg {
        pname = "runtime.osx-x64.Microsoft.NETCore.DotNetAppHost";
        version = "10.0.16";
        hash = "sha512-2ncbTUEse/JnzbqtvhTr8dZ8/Eyzx850aH2qRED9cyf5mV4UF9bpN1ttBTIqNSM6oFQhGkOkty1xUkcyzQeDKw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.osx-x64";
        version = "10.0.16";
        hash = "sha512-cgYYSgxonrENU81JRjDXNbyGOjHJATmWW4ei9OG3aaVtPTeUi0ZKa8MZ8T7eC8oK029tytu2FztSqs/lOaXl3A==";
      })
    ];
    win-arm64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.win-arm64";
        version = "10.0.16";
        hash = "sha512-vPc5r+xo1bYsCI0cfbxNdKRkBa1yXDY907Ot6cxmpbQuxDsxOzXxinX6ubpsAi6621lbn/yBdeKaaG3TBkkTDA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.win-arm64";
        version = "10.0.16";
        hash = "sha512-egQ5BxaVWQ3Z6dl7CLnTL/+lewNA3YmHppdlNT/B9libMjglYB0dhTilwY8MCaBBPE3+5xMPCkNyB9DdigqLtg==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.win-arm64";
        version = "10.0.16";
        hash = "sha512-BRPfBALf7C0/bu0KfVf9bDC5TSUcx+oLy3uBrSIKPQ7t6E7zAyUgEAysNI6M5xauTdqPqtTRRzHfDr1IxQsGxg==";
      })
      (fetchNupkg {
        pname = "runtime.win-arm64.Microsoft.NETCore.DotNetAppHost";
        version = "10.0.16";
        hash = "sha512-+8d/zobGEO8IrL4Rb0U511jQgt7ksS2woFb2/TpU2PyXeCYXUPB2wV7s0a2wntdGjZZmVZ7UxVRXvlqg30B7eA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.win-arm64";
        version = "10.0.16";
        hash = "sha512-oYulTfbLhiQ8ST89R5lRxEv90aPjypLEo/eTiINo/WU1mAG9vEZ80GKwvkcVeHMWrMKT7e9bSDu1nrJmX/Q4Gw==";
      })
    ];
    win-x64 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.win-x64";
        version = "10.0.16";
        hash = "sha512-CMcHZJagMnY4EbghsW3GXoGj5NVbxqEpKARSWPXnFoyZAogGrHsTb0dJR6iwJEUkh02C5DqhqNu1rb1oZ565nw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.win-x64";
        version = "10.0.16";
        hash = "sha512-FA8DSWVEJ9Skq8/aHvJjddf8/yeOthgNK0EO82vMq+y9vr7hlLAD8ZA3Nw6IQU0kyWF2aLfo2yt9eZL/U3IvZA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.win-x64";
        version = "10.0.16";
        hash = "sha512-gnVIqE78xDQTDYvgtPmXeD34YvMTOsNE31MFmnYTA3C+WtfW89ZOdaNaSsA44q5dKJwxEtxy1WKgVhJQmFxW9A==";
      })
      (fetchNupkg {
        pname = "runtime.win-x64.Microsoft.NETCore.DotNetAppHost";
        version = "10.0.16";
        hash = "sha512-AlZsCHrR5l/DlthHlW23W5prZdpLYEot0gEWDoElkhbEiz/BEW5D5ZM4V4+zMamcuPdg/NC8OXCp/h2O46u8jA==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.win-x64";
        version = "10.0.16";
        hash = "sha512-6Kd3q0lsxK1YpVmCe8/1C7pT3PesT5t5iOV8jtTuoJpBedk9pI+b2XbSAVPfffB8m+JLmg7yXK1rAd/J1bLmiw==";
      })
    ];
    win-x86 = [
      (fetchNupkg {
        pname = "Microsoft.AspNetCore.App.Runtime.win-x86";
        version = "10.0.16";
        hash = "sha512-XDVuPo5j294tbH5XmbtFJWTdTGhUY4oz+5Sivf4XGSWDwX+vRBAf6dKWbkNu99UTG8Bkiq619nNX9AWuMW0Isw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Host.win-x86";
        version = "10.0.16";
        hash = "sha512-Y3YMAURk72twiFFTfjuBLpbPqiiTxu49M+8jN1wuK/6W0653GRxwmyiSJN6ZSG+Lr6rPSj/8Elck2ts0sMo66w==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.win-x86";
        version = "10.0.16";
        hash = "sha512-ghoDzIOy3vAQsRp98JiemlFkFBRM2btUHLNFepz37dfGWPtzFVSCOjBej0IM73ShAeO+BmA5zwFLE7OrNRmRbg==";
      })
      (fetchNupkg {
        pname = "runtime.win-x86.Microsoft.NETCore.DotNetAppHost";
        version = "10.0.16";
        hash = "sha512-VTPcNLWFteyFfUPkyNw7vp92ywKfYTggqwIqwNFg5LgbRittTkHpfURvuXTS2p8oEwEkMtUPC+FwhR18DXzgJw==";
      })
      (fetchNupkg {
        pname = "Microsoft.NETCore.App.Runtime.NativeAOT.win-x86";
        version = "10.0.16";
        hash = "sha512-bXXObUT/8cWWvNG6Aynrb7tVeDnGkvC8hPp3guoGz3RumIo+WPHd13I9QJ7hLbBaQMBPOpWTfE9gyqJZS9tjng==";
      })
    ];
  };

in
rec {
  release_10_0 = "10.0.16";

  aspnetcore_10_0 = buildAspNetCore {
    version = "10.0.16";
    srcs = {
      linux-riscv64 = {
        url = "https://github.com/liberodark/dotnet_riscv/releases/download/10.0.111/dotnet-sdk-10.0.111-linux-riscv64.tar.gz";
        hash = "sha512-+dA0vf63mVr1JREoVfK4c+qE8vgAdm/6jAFAyLGPiAPnbgUS8IjANEVolug/xPks3/bjpYEFx9+cRA3UWi0inA==";
      };
      linux-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.16/aspnetcore-runtime-10.0.16-linux-arm.tar.gz";
        hash = "sha512-fYvUkoGTJb0fYXvafMxRHacOVpC/HHcNx6zKqUrobrzwq8n26vTVKzh5nmy3d+ruzd1NgcCrdvVholV6tFm9Yg==";
      };
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.16/aspnetcore-runtime-10.0.16-linux-arm64.tar.gz";
        hash = "sha512-j3ttM1Dpxzh/pV3I3rGcinl0YnFNODQ/AW72w4jMeMOLyfxd+l4xfyCY3NlopD3ReS39zfJdKb0Vh+ax+9PQ9g==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.16/aspnetcore-runtime-10.0.16-linux-x64.tar.gz";
        hash = "sha512-g7P7XHMNEY49/COz7DvFKzNAv3k6c+0WweTRX8i6+F6+S01S9cotxULdpnpVwGC8iREgS6LzIX1LZEuWbPGqcg==";
      };
      linux-musl-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.16/aspnetcore-runtime-10.0.16-linux-musl-arm.tar.gz";
        hash = "sha512-pL2QB3+bdmxkxz37EvcdgNnxczUBFupVZWdSNTEokE0XILPhheJ7dNS/isoUaVP+ELzappIQlg7hE3/IupWUGg==";
      };
      linux-musl-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.16/aspnetcore-runtime-10.0.16-linux-musl-arm64.tar.gz";
        hash = "sha512-vtw0Te8XWzjgGhcJAkyVArhlD41om+UCZqRIhi7gK3S0cfSvQRVJ8TgXOi53b9ti9YjVhhAJtFJSGlCd1brqIQ==";
      };
      linux-musl-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.16/aspnetcore-runtime-10.0.16-linux-musl-x64.tar.gz";
        hash = "sha512-Fm9LShJY4ZaqBTiqp33uJCWCI2db+ZnaTMKxEvYPbujh1mAb4HL1JP6GgbsX0kjrqNx8zitcjdCOCMUIkq8GKQ==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.16/aspnetcore-runtime-10.0.16-osx-arm64.tar.gz";
        hash = "sha512-TkGHeocVjLKGfeQ4InRxoa/Nyz5+wELYnUWLXgs1GR9pQ0a+f/hdysMcvQ3GRnq6I4HBi4b5uH6ZyVbbQO+E6g==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.16/aspnetcore-runtime-10.0.16-osx-x64.tar.gz";
        hash = "sha512-fu9wHbzFr2CT5YN129NpBQxeU+Pjq0psj6xgnR2LuM+OycUlB02vtY/H0NCCm73fQKZE6WsWtzpCArLMgK+7ug==";
      };
    };
  };

  runtime_10_0 = buildNetRuntime {
    version = "10.0.16";
    srcs = {
      linux-riscv64 = {
        url = "https://github.com/liberodark/dotnet_riscv/releases/download/10.0.111/dotnet-sdk-10.0.111-linux-riscv64.tar.gz";
        hash = "sha512-+dA0vf63mVr1JREoVfK4c+qE8vgAdm/6jAFAyLGPiAPnbgUS8IjANEVolug/xPks3/bjpYEFx9+cRA3UWi0inA==";
      };
      linux-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.16/dotnet-runtime-10.0.16-linux-arm.tar.gz";
        hash = "sha512-PTrfrQstc2AkKEBGhcg4taqU2P9gvqmy7QwOVHQrkvdgkQ6EquXFIRLhAYT2UnLWNtt4ZzoE5ByjiQiPNLsVgw==";
      };
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.16/dotnet-runtime-10.0.16-linux-arm64.tar.gz";
        hash = "sha512-tJ4Kyy7IwMDUexDXqu9NQA879iGCO/NSLlifo//ir9JyihuEBe9bwt9v9dBOx3OJh4vAwONR0v4Hv6xuG4iVxw==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.16/dotnet-runtime-10.0.16-linux-x64.tar.gz";
        hash = "sha512-tM2FChouNSVCIDcu6CX+yiAt8/UdhpwU57mOo0juElw7vE9vpBJw9zBB06FnysIBDxSKouMHDHeR7rda1wYmXQ==";
      };
      linux-musl-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.16/dotnet-runtime-10.0.16-linux-musl-arm.tar.gz";
        hash = "sha512-gG5NI6gLiJwQBINJlOyn+Nb1eCM1vyXz+RIFESnTnVrjHdbxDlykHN0uyvIxSUBxSiLO4D+sD/rFjjxe5fGvyQ==";
      };
      linux-musl-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.16/dotnet-runtime-10.0.16-linux-musl-arm64.tar.gz";
        hash = "sha512-EZBsBoMjhJjqQ0lU4xEchCYePOBJUOn3r4nVwZquPSuFczIQXyLPQTTPxfnmLLi+YVv5M0pevb5lzkEJ81j5ZQ==";
      };
      linux-musl-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.16/dotnet-runtime-10.0.16-linux-musl-x64.tar.gz";
        hash = "sha512-KdQKYbsleZoOXaRH6xd9Hjnq87Eaf4S//je+SfpcqWr8GJHH/aqHHLBTBjwWT7e8Hvgl8fk10rQc0nsnmVteSw==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.16/dotnet-runtime-10.0.16-osx-arm64.tar.gz";
        hash = "sha512-Mzc+M8VDliwCk2dhwfXw+nZolrUD+Hi8S2vLFTF18VleJ4jECpyFkr/DOM/BMIAYlmjMm5fbo5bYNw3uG6cn9w==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.16/dotnet-runtime-10.0.16-osx-x64.tar.gz";
        hash = "sha512-0O4oBxIXKOAeBSD46Hxs7D8LRQyG5s60HlK3PfKgLPXxPZhF98LfAIWukzRnEMTeEskd2v4HnTNvXOeLmi+lyw==";
      };
    };
  };

  sdk_10_0_4xx = buildNetSdk {
    version = "10.0.405";
    srcs = {
      linux-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.405/dotnet-sdk-10.0.405-linux-arm.tar.gz";
        hash = "sha512-mDK8N130w5X9taoDPqpp/CSzZf+5Q1rr+AfkZrpgRx52K9PDTQs9fSpnVZkmqgTCUObbVl++53xZICOQBvoajQ==";
      };
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.405/dotnet-sdk-10.0.405-linux-arm64.tar.gz";
        hash = "sha512-7dEcZxIMAcpWdUf16vAY+/9trX878JslKLgfTlLJmuyTG+OkhlUleLmIk37z+r96CX6dn9yRRzx5UDrjzujXuw==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.405/dotnet-sdk-10.0.405-linux-x64.tar.gz";
        hash = "sha512-BBlNl8CONxuakfoGF60j3GsijT98d2IBwBrxQz1Wn5Xz8wyIxmF8O7xw9U64tMQzOosCvbPsgPtoTc5U4qN9pQ==";
      };
      linux-musl-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.405/dotnet-sdk-10.0.405-linux-musl-arm.tar.gz";
        hash = "sha512-Ppx+JYJjyuC2c+ymJ1Ko5Sfh1OKxeG8jUqMvnFBt8/ZmAcviSCNWSTUKQv0Rz5s9g4MyfL4Tj2nD5vnn5HASjQ==";
      };
      linux-musl-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.405/dotnet-sdk-10.0.405-linux-musl-arm64.tar.gz";
        hash = "sha512-QeubtQKE2EAOUnpUWb08uC6nU6EzzI4enZJjvTHkQS+B53qA1SAv+YgK4Q9s+90L0bzPKIvPXbeVh28bfL4SIQ==";
      };
      linux-musl-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.405/dotnet-sdk-10.0.405-linux-musl-x64.tar.gz";
        hash = "sha512-195y6brR+iWgMW9fTt74AZ4gNfkys+XmcjOTFbaPt0ovBskMzmVDeXu7sPonMiQuJ/PirNE7VG6yWqI44mENfg==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.405/dotnet-sdk-10.0.405-osx-arm64.tar.gz";
        hash = "sha512-STD949BcgF6oEZU9GP2tY53FsG2GWiSly/oZVS7BNrXNMHldc8nKxd9Ox+P4ySNt8VTS7bPuOtvuAVb2dM9FQw==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.405/dotnet-sdk-10.0.405-osx-x64.tar.gz";
        hash = "sha512-e/q7syJb+Ukyu8IuK9c2tBmMRBGEXeJeDyDIkKzAGNN0iTLiQxEKN40yjk/vRoaeSE10B4sYD79Zb13tItt35Q==";
      };
    };
    inherit commonPackages hostPackages targetPackages;
    runtime = runtime_10_0;
    aspnetcore = aspnetcore_10_0;
  };

  sdk_10_0_1xx = buildNetSdk {
    version = "10.0.116";
    srcs = {
      linux-riscv64 = {
        url = "https://github.com/liberodark/dotnet_riscv/releases/download/10.0.111/dotnet-sdk-10.0.111-linux-riscv64.tar.gz";
        hash = "sha512-+dA0vf63mVr1JREoVfK4c+qE8vgAdm/6jAFAyLGPiAPnbgUS8IjANEVolug/xPks3/bjpYEFx9+cRA3UWi0inA==";
      };
      linux-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.116/dotnet-sdk-10.0.116-linux-arm.tar.gz";
        hash = "sha512-l4GzQSrfLlCR/dwQ946jTW3b1FU2+ITabTtkqhRwHaxBoXIbOcbO5imootjUcPtvpd4X2wV0oY47XJ1MNsxoIQ==";
      };
      linux-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.116/dotnet-sdk-10.0.116-linux-arm64.tar.gz";
        hash = "sha512-Ez45QJ78sCgGoD5iTc2rShVIFK3fDVr5xAT9Z/Ve4nVWMhNLfdU8YVPXHfXkfdStc3EIYsjQoo+KvA/C5whEqA==";
      };
      linux-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.116/dotnet-sdk-10.0.116-linux-x64.tar.gz";
        hash = "sha512-izOKdTk9Tj0bD72QMNrP5qTGcBySP5c0uS6HFr1EypXc+MDpJ4pJULQpXVHS0c4JAJ6fv9xcuzI28eKna49OEg==";
      };
      linux-musl-arm = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.116/dotnet-sdk-10.0.116-linux-musl-arm.tar.gz";
        hash = "sha512-E00mVWCHfVVJTJMHOR3OBQ1HQ/qjZT4rrbQhOnWnNbC1Ih5mpSCFSMU3Ps8v8m9mFqkD8tHfJBO4J0fM7/HrEg==";
      };
      linux-musl-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.116/dotnet-sdk-10.0.116-linux-musl-arm64.tar.gz";
        hash = "sha512-rQH9N1h3BpnVQjzkkVCutC6Emzsfm7bBX8xn0TP75gUyDDD684+hfZfifSLqLvZOAtfrvyaM/ZG5YPpDmDwlfw==";
      };
      linux-musl-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.116/dotnet-sdk-10.0.116-linux-musl-x64.tar.gz";
        hash = "sha512-ZpzI+b+wcynNg0bE8ZZgRR7pqYLQspqs3TYnjvqqSeJRtbn2PturpcGFWjQqTCi0eozEPpME8Pqn+Fb8Duvj3g==";
      };
      osx-arm64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.116/dotnet-sdk-10.0.116-osx-arm64.tar.gz";
        hash = "sha512-j2oBBJx8A7xjyfh5STUml00N5aQPVfL7ugAYm96rLYOQoCKidWp0RXDjEFb4GuhI8G5iF+frqFxGx6PcJVrLxA==";
      };
      osx-x64 = {
        url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.116/dotnet-sdk-10.0.116-osx-x64.tar.gz";
        hash = "sha512-BJfWADtVCGh+IJrnfccRXh1jfMpg2zIi7RcKWfhVLgIeoj/txyV/bktFfkgGECTo6UvtTmMMwBPAKiXiwsiqmQ==";
      };
    };
    inherit commonPackages hostPackages targetPackages;
    runtime = runtime_10_0;
    aspnetcore = aspnetcore_10_0;
  };

  sdk_10_0 = sdk_10_0_4xx;
}
