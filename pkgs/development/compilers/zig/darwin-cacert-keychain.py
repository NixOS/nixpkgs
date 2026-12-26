#!/usr/bin/env python3
"""Convert a PEM CA bundle to a minimal Apple keychain database.

Zig on macOS only reads system keychains for its TLS roots.  Writing the
Nixpkgs CA bundle into the keychain format lets an interposed open() redirect
Zig's hard-coded keychain paths to the output of this script inside the sandbox
"""

import base64
import re
import struct
import sys

PEM_CERTIFICATE = re.compile(
    rb"-----BEGIN CERTIFICATE-----(.*?)-----END CERTIFICATE-----",
    re.DOTALL,
)

# struct ApplDbHeader
APPL_DB_HEADER = struct.Struct(">4sIIII")
# struct ApplDbSchema
APPL_DB_SCHEMA = struct.Struct(">II")
# struct TableHeader
TABLE_HEADER = struct.Struct(">7I")
# struct X509CertHeader
X509_CERT_HEADER = struct.Struct(">15I")

X509_CERTIFICATE = 0x80001000
HEADER_SIZE = APPL_DB_HEADER.size
SCHEMA_OFFSET = HEADER_SIZE


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(f"usage: {sys.argv[0]} CA-BUNDLE OUTPUT")

    with open(sys.argv[1], "rb") as bundle_file:
        pem = bundle_file.read()

    certificates = [
        base64.b64decode(b"".join(match.split()))
        for match in PEM_CERTIFICATE.findall(pem)
    ]
    if not certificates:
        raise SystemExit(f"no certificates found in {sys.argv[1]}")

    table_header_size = TABLE_HEADER.size
    records_start = table_header_size + 4 * len(certificates)
    assert records_start % 4 == 0

    records = []
    record_offsets = []
    offset = records_start
    for index, certificate in enumerate(certificates):
        record_offsets.append(offset)
        header = X509_CERT_HEADER.pack(
            X509_CERT_HEADER.size + len(certificate),
            index + 1,
            0,
            0,
            len(certificate),
            *([0] * 10),
        )
        record = header + certificate
        record += b"\0" * (-len(record) % 4)
        records.append(record)
        offset += len(record)

    keychain = bytearray()
    # ApplDbHeader: signature, version, header_size, schema_offset, auth_offset
    keychain += APPL_DB_HEADER.pack(
        b"kych", 0, HEADER_SIZE, SCHEMA_OFFSET, 0
    )
    assert len(keychain) == SCHEMA_OFFSET

    # ApplDbSchema followed by one table offset, relative to schema_offset.
    table_offset = APPL_DB_SCHEMA.size + 4
    keychain += APPL_DB_SCHEMA.pack(table_offset, 1)
    keychain += struct.pack(">I", table_offset)

    # TableHeader, record offset list, and aligned certificate records.
    keychain += TABLE_HEADER.pack(
        offset, X509_CERTIFICATE, len(certificates), 0, 0, 0, 0
    )
    for record_offset in record_offsets:
        keychain += struct.pack(">I", record_offset)
    assert len(keychain) == SCHEMA_OFFSET + table_offset + records_start
    for record in records:
        keychain += record

    if len(keychain) > 0xFFFFFFFF:
        raise SystemExit("keychain database is too large")

    with open(sys.argv[2], "wb") as output_file:
        output_file.write(keychain)


if __name__ == "__main__":
    main()
