#!/usr/bin/env python3
"""Combine the SDK activation entries with the app's DPI settings for cross builds."""
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

paths = sys.argv[sys.argv.index('-manifest') + 1:]
assert len(paths) == 3 and paths[2].startswith('-out:')
generated, manifest = (ET.parse(path) for path in paths[:2])
assembly = '{urn:schemas-microsoft-com:asm.v1}assembly'
assert generated.getroot().tag == manifest.getroot().tag == assembly
for name, ns in (('', 'asm.v1'), ('asmv3', 'asm.v3'), ('winrtv1', 'winrt.v1'), ('compat', 'compatibility.v1')):
    ET.register_namespace(name, 'urn:schemas-microsoft-com:' + ns)
ET.register_namespace('dpi', 'http://schemas.microsoft.com/SMI/2016/WindowsSettings')
for node in generated.getroot():
    if node.tag.split('}')[-1] not in ('file', 'dependency', 'comInterfaceExternalProxyStub'):
        raise RuntimeError('Unexpected manifest element ' + node.tag)
    manifest.getroot().append(node)
content = ET.tostring(manifest.getroot(), encoding='utf-8', xml_declaration=True)
Path(paths[2][5:]).write_bytes(content)
