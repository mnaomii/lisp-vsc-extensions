"""Build lisp-colors.vsix next to this script. Standard library only.

Run from any folder:  python build.py
The name and version come from package.json, so the output name is fixed.
"""
import json
import os
import zipfile
from xml.sax.saxutils import escape, quoteattr

HERE = os.path.dirname(os.path.abspath(__file__))
FILES = ["package.json", "extension.js", "language-configuration.json", "lisp.tmLanguage.json"]


def manifest_xml(pkg):
    return (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<PackageManifest Version="2.0.0" '
        'xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011" '
        'xmlns:d="http://schemas.microsoft.com/developer/vsx-schema-design/2011">\n'
        "  <Metadata>\n"
        f"    <Identity Language=\"en-US\" Id={quoteattr(pkg['name'])} "
        f"Version={quoteattr(pkg['version'])} Publisher={quoteattr(pkg['publisher'])} />\n"
        f"    <DisplayName>{escape(pkg['displayName'])}</DisplayName>\n"
        f"    <Description xml:space=\"preserve\">{escape(pkg['description'])}</Description>\n"
        f"    <Categories>{escape(', '.join(pkg.get('categories', [])))}</Categories>\n"
        "  </Metadata>\n"
        "  <Installation>\n"
        '    <InstallationTarget Id="Microsoft.VisualStudio.Code" />\n'
        "  </Installation>\n"
        "  <Dependencies />\n"
        "  <Assets>\n"
        '    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true" />\n'
        "  </Assets>\n"
        "</PackageManifest>\n"
    )


CONTENT_TYPES = (
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">\n'
    '  <Default Extension="json" ContentType="application/json" />\n'
    '  <Default Extension="vsixmanifest" ContentType="text/xml" />\n'
    '  <Default Extension="xml" ContentType="text/xml" />\n'
    "</Types>\n"
)


def main():
    with open(os.path.join(HERE, "package.json"), encoding="utf-8") as f:
        pkg = json.load(f)
    out = os.path.join(HERE, "lisp-colors.vsix")
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", CONTENT_TYPES)
        z.writestr("extension.vsixmanifest", manifest_xml(pkg))
        for name in FILES:
            z.write(os.path.join(HERE, name), "extension/" + name)
    with zipfile.ZipFile(out) as z:
        print("\n".join(z.namelist()))
    print("built " + out)


if __name__ == "__main__":
    main()
