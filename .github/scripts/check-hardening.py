"""Fail the build when a native library lacks the protections it should ship with."""
import struct
import subprocess
import sys
import tempfile
import zipfile


def check(name, data):
    if name.endswith(".dll"):
        header = struct.unpack_from("<I", data, 0x3c)[0] + 24
        flags = struct.unpack_from("<H", data, header + 70)[0]
        wanted = {"ASLR": 0x40, "DEP": 0x100, "Control Flow Guard": 0x4000}
        return [label for label, bit in wanted.items() if not flags & bit]
    if name.endswith(".so"):
        with tempfile.NamedTemporaryFile() as library:
            library.write(data)
            library.flush()
            dynamic = subprocess.check_output(["readelf", "-W", "-d", "-l", library.name], text=True)
        missing = [label for label, text in (("RELRO", "GNU_RELRO"), ("BIND_NOW", "BIND_NOW")) if text not in dynamic]
        if "RPATH" in dynamic or "RUNPATH" in dynamic:
            missing.append("no RPATH or RUNPATH")
        return missing
    return []


with zipfile.ZipFile(sys.argv[1]) as jar:
    libraries = [name for name in jar.namelist() if name.endswith((".so", ".dll", ".dylib"))]
    if not libraries:
        sys.exit("No native library in the JAR")
    for name in libraries:
        missing = check(name, jar.read(name))
        if missing:
            sys.exit(f"{name} is missing: {', '.join(missing)}")
        print(f"{name}: hardening checks passed")
