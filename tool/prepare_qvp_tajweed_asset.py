#!/usr/bin/env python3
"""Fetch the pinned Quran.ws Tajweed scheme from npm for offline native builds."""

import base64
import hashlib
import json
import pathlib
import tarfile
import urllib.request

PACKAGE = "@quran.ws/tajweed-schemes"
VERSION = "0.6.0"
METADATA_URL = "https://registry.npmjs.org/%40quran.ws%2Ftajweed-schemes/0.6.0"
OUTPUT = pathlib.Path("assets/qvp/tajweed")
SCHEME = "dar-al-maarifa.qtd"


def fetch(url: str) -> bytes:
    request = urllib.request.Request(
        url, headers={"User-Agent": "MomkenQuran-build/1.0"}
    )
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def main() -> None:
    metadata = json.loads(fetch(METADATA_URL))
    if metadata.get("name") != PACKAGE or metadata.get("version") != VERSION:
        raise SystemExit("Unexpected Quran.ws Tajweed npm package identity.")
    dist = metadata.get("dist", {})
    tarball_url = dist.get("tarball")
    integrity = dist.get("integrity", "")
    if not tarball_url or not integrity.startswith("sha512-"):
        raise SystemExit("The npm package has no SHA-512 integrity declaration.")

    archive = fetch(tarball_url)
    actual = base64.b64encode(hashlib.sha512(archive).digest()).decode("ascii")
    if actual != integrity.removeprefix("sha512-"):
        raise SystemExit("Quran.ws Tajweed npm tarball failed SHA-512 verification.")

    candidates = []
    import io

    with tarfile.open(fileobj=io.BytesIO(archive), mode="r:gz") as bundle:
        for member in bundle.getmembers():
            if member.isfile() and member.name.endswith("/draws/" + SCHEME):
                candidates.append(member)
        if len(candidates) != 1:
            raise SystemExit(
                f"Expected one {SCHEME} in {PACKAGE}@{VERSION}, found {len(candidates)}."
            )
        stream = bundle.extractfile(candidates[0])
        if stream is None:
            raise SystemExit("Could not read the published Tajweed scheme.")
        payload = stream.read()

    if not payload.startswith(b"QTD1"):
        raise SystemExit("The published Dar al-Ma'arifa file is not a QTD1 scheme.")

    OUTPUT.mkdir(parents=True, exist_ok=True)
    target = OUTPUT / SCHEME
    target.write_bytes(payload)
    digest = hashlib.sha256(payload).hexdigest()
    (OUTPUT / (SCHEME + ".sha256")).write_text(digest + "\n", encoding="ascii")
    (OUTPUT / "VERSION.txt").write_text(VERSION + "\n", encoding="ascii")
    print(f"Prepared verified {PACKAGE}@{VERSION}: {len(payload)} bytes, sha256 {digest}")


if __name__ == "__main__":
    main()
