{
  symlinkJoin,
  xrt,
  xrt-plugin-amdxdna,
}:

# Merge xrt (headers) with xrt-plugin-amdxdna (NPU-aware libs).
# The plugin comes first so that its libs take precedence over the base xrt ones.
symlinkJoin {
  pname = "xrt-amdxdna";
  inherit (xrt) version;

  paths = [
    xrt-plugin-amdxdna
    xrt
  ];

  meta = xrt-plugin-amdxdna.meta // {
    description = "Xilinx Runtime with AMD XDNA NPU support for Ryzen AI";
  };
}
