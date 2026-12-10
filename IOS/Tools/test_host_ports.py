#!/usr/bin/env python3
"""Check basic reachability from WSL to the Windows host."""
import socket
import subprocess
import sys

host = sys.argv[1] if len(sys.argv) > 1 else "172.19.240.1"
ports = [int(p) for p in sys.argv[2:]] or [27015, 8081, 8000]

print(f"host={host}")
try:
    out = subprocess.run(["ping", "-c", "2", "-W", "2", host], capture_output=True, text=True, timeout=10)
    print("ping rc:", out.returncode)
    print(out.stdout.strip().splitlines()[-1] if out.stdout.strip() else out.stderr.strip())
except Exception as exc:
    print("ping error:", exc)

for port in ports:
    try:
        with socket.create_connection((host, port), 4):
            print(f"TCP {port}: OK")
    except Exception as exc:
        print(f"TCP {port}: FALHOU ({exc})")
