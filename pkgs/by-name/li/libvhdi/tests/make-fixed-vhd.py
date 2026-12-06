from pathlib import Path
import struct
import sys


def make_fixed_vhd(path):
    # A fixed VHD is the raw disk followed by a 512-byte big-endian footer.
    disk = bytearray(512 * 4 * 17)
    marker = b"nixpkgs VHD\n"
    disk[510 : 510 + len(marker)] = marker

    footer = bytearray(
        struct.pack(
            ">8sIIQI4sI4sQQHBBII16sB427x",
            b"conectix",
            2,  # Reserved features bit.
            0x00010000,  # Format version 1.0.
            0xFFFFFFFFFFFFFFFF,  # No dynamic header.
            0,  # Seconds since 2000-01-01 UTC.
            b"nix ",
            0x00010000,  # Creator version 1.0.
            b"Wi2k",
            len(disk),  # Original disk size.
            len(disk),  # Current disk size.
            1, 4, 17,  # Cylinders, heads, sectors per track.
            2,  # Fixed disk type.
            0,  # Checksum placeholder.
            bytes.fromhex("00112233445566778899aabbccddeeff"),
            0,  # No saved state.
        )
    )
    struct.pack_into(">I", footer, 64, ~sum(footer) & 0xFFFFFFFF)
    path.write_bytes(disk + footer)


make_fixed_vhd(Path(sys.argv[1]))
