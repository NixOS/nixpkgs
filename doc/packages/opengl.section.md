# OpenGL {#sec-opengl}

OpenGL support varies depending on which hardware is used and which drivers are available and loaded.

Broadly, we support both GL vendors: Mesa and NVIDIA.

## NixOS Desktop {#nixos-desktop}

The NixOS desktop or other non-headless configurations are the primary target for OpenGL libraries and applications. The current solution for discovering which drivers are available is based on [libglvnd](https://gitlab.freedesktop.org/glvnd/libglvnd). `libglvnd` performs "vendor-neutral dispatch", trying a variety of techniques to find the system's GL implementation. In practice, this will be either via standard GLX for X11 users or EGL for Wayland users, and supporting either NVIDIA or Mesa extensions.

## Nix on GNU/Linux {#nix-on-gnulinux}

If you are using a non-NixOS GNU/Linux/X11 desktop with free software video drivers, consider launching OpenGL-dependent programs from Nixpkgs with Nixpkgs versions of `libglvnd` and `mesa` in `LD_LIBRARY_PATH`. For Mesa drivers, the Linux kernel version doesn't have to match nixpkgs.

For proprietary video drivers, you might have luck with also adding the corresponding video driver package.

## Vulkan {#sec-vulkan}

On a non-NixOS GNU/Linux system, Vulkan applications from Nixpkgs can fail to initialize even when the distribution's Vulkan drivers work for system applications. Nixpkgs applications look for GPU driver libraries in `/run/opengl-driver`, which NixOS provides but most other distributions do not. The Nix-provided Vulkan loader may find the ICD manifests in `/usr/share/vulkan/icd.d`, but it cannot load the driver libraries they reference, because the Nix dynamic linker does not search the distribution's library directories. Common errors include:

```
Failed to create surface for any enabled backend: {}
vkCreateInstance: Found no drivers!
libvulkan_intel.so: cannot open shared object file: No such file or directory
```

Do not work around this by adding the distribution's library directory, such as `/usr/lib/x86_64-linux-gnu`, to `LD_LIBRARY_PATH`. That can mix the distribution's C library with Nix-built applications and cause errors such as `GLIBC_2.44 not found`.

There are two ways to make the drivers available:

- If you have root access, populate `/run/opengl-driver` with Nixpkgs graphics drivers. For Home Manager users, the [`targets.genericLinux.gpu`](https://nix-community.github.io/home-manager/usage/gpu-non-nixos.html#sec-usage-gpu-non-nixos) option generates a setup script and a `tmpfiles.d` configuration that does this. Applications then find the drivers without being wrapped.
- Otherwise, launch the application with a Vulkan wrapper from [nixGL](https://github.com/nix-community/nixGL). Use `nixVulkanIntel` for Mesa drivers or `nixVulkanNvidia` for the proprietary NVIDIA driver:

  ```ShellSession
  $ nix run --impure github:nix-community/nixGL#nixVulkanIntel -- <program>
  ```

  When the application comes from a specific Nixpkgs revision, pass that revision with `--override-input nixpkgs` so that nixGL uses the same C library version.

The wrapper provides Nix-built driver libraries and their dependencies, and points the Vulkan loader at the corresponding Nix ICD manifests.
