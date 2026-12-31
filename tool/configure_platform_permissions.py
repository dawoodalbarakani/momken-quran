#!/usr/bin/env python3
"""Apply least-privilege network permissions to generated Flutter platforms."""

from pathlib import Path
import xml.etree.ElementTree as ET

ANDROID_PERMISSION = "android.permission.INTERNET"
ANDROID_NS = "http://schemas.android.com/apk/res/android"
ET.register_namespace("android", ANDROID_NS)


def configure_android() -> None:
    path = Path("android/app/src/main/AndroidManifest.xml")
    if not path.exists():
        return
    tree = ET.parse(path)
    root = tree.getroot()
    permission_tag = "uses-permission"
    present = {
        node.get(f"{{{ANDROID_NS}}}name")
        for node in root.findall(permission_tag)
    }
    if ANDROID_PERMISSION not in present:
        permission = ET.Element(permission_tag)
        permission.set(f"{{{ANDROID_NS}}}name", ANDROID_PERMISSION)
        application = root.find("application")
        if application is None:
            root.append(permission)
        else:
            root.insert(list(root).index(application), permission)
        tree.write(path, encoding="utf-8", xml_declaration=True)
        print(f"Added {ANDROID_PERMISSION} to {path}")


def configure_macos() -> None:
    for relative in (
        "macos/Runner/DebugProfile.entitlements",
        "macos/Runner/Release.entitlements",
    ):
        path = Path(relative)
        if not path.exists():
            continue
        tree = ET.parse(path)
        root = tree.getroot()
        key = "com.apple.security.network.client"
        keys = [node.text for node in root.findall("key")]
        if key not in keys:
            key_node = ET.Element("key")
            key_node.text = key
            value_node = ET.Element("true")
            root.extend((key_node, value_node))
            tree.write(path, encoding="utf-8", xml_declaration=True)
            print(f"Enabled outbound network client entitlement in {path}")


def main() -> None:
    configure_android()
    configure_macos()
    print(
        "Platform permissions configured. iOS, Windows Win32 and Linux desktop "
        "do not require runtime permission prompts for HTTPS or app-private "
        "support-directory storage. Packaged Windows/Flatpak distributions "
        "must declare their network capability in their packaging manifest."
    )


if __name__ == "__main__":
    main()
