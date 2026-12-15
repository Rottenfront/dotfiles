#!/usr/bin/env python3
"""Print one power sample from the Zenbook's AMD gpu_metrics v3.0 table."""

import struct
import sys
from pathlib import Path


METRICS_HEADER = (264, 3, 0)  # Size in bytes, format revision, content revision
# Byte offsets of the uint32 power fields in Linux's gpu_metrics_v3_0.
POWER_FIELDS = ((132, "CPU cores"), (124, "iGPU graphics"), (112, "APU package"))


def main():
    errors = []
    for path in sorted(Path("/sys/class/drm").glob("card[0-9]*/device/gpu_metrics")):
        try:
            data = path.read_bytes()
        except OSError as error:
            errors.append(f"{path}: {error.strerror}")
            continue

        if (
            len(data) != METRICS_HEADER[0]
            or struct.unpack_from("<HBB", data) != METRICS_HEADER
        ):
            continue

        for offset, label in POWER_FIELDS:
            (milliwatts,) = struct.unpack_from("<I", data, offset)
            reading = (
                "unavailable" if milliwatts == 0xFFFFFFFF else f"{milliwatts / 1000:.2f} W"
            )
            print(f"{label:<14} {reading}")
        return 0

    print("No readable AMD gpu_metrics v3.0 table found.", file=sys.stderr)
    for error in errors:
        print(error, file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
