import json
import pathlib
import re

ROOT = pathlib.Path("/root/sorot")

# Strings that must read the same in English and Indonesian: tool names,
# brand marks, and anything a user sees inside a chip.
SAME = {
    "tool.uppercase.title", "tool.lowercase.title", "tool.titlecase.title",
    "tool.slug.title", "tool.copyplain.title", "tool.trimlines.title",
    "tool.sortlines.title", "tool.uniquelines.title", "tool.base64.title",
    "tool.sha256.title", "tool.md5.title", "tool.prettyjson.title",
    "tool.minifyjson.title", "tool.urlencode.title", "tool.urldecode.title",
    "tool.jwt.title", "tool.unit.title", "tool.timestamp.title",
    "tool.tsv.title", "tool.csv.title",
}

OVERRIDES = {
    "tool.uppercase.title": "UPPERCASE",
    "tool.lowercase.title": "lowercase",
    "tool.titlecase.title": "Title Case",
    "tool.copyplain.title": "Copy plain",
    "tool.trimlines.title": "Trim lines",
    "tool.sortlines.title": "Sort lines",
    "tool.uniquelines.title": "Dedupe lines",
    "tool.prettyjson.title": "Pretty JSON",
    "tool.minifyjson.title": "Minify JSON",
    "tool.urlencode.title": "Encode URL",
    "tool.urldecode.title": "Decode URL",
    "tool.jwt.title": "Read JWT",
    "tool.unit.title": "Convert unit",
    "tool.timestamp.title": "Convert time",
    "tool.tsv.title": "Copy TSV",
    "tool.csv.title": "Copy CSV",
    "tool.slug.title": "Slug",
}


def main():
    path = ROOT / "Sorot/Sorot/Resources/Localizable.xcstrings"
    data = json.loads(path.read_text())

    for key, entry in data["strings"].items():
        loc = entry.setdefault("localizations", {})
        source = loc.get("id", {}).get("stringUnit", {}).get("value", key)
        if key in OVERRIDES:
            english = OVERRIDES[key]
        elif key in SAME:
            english = source
        else:
            english = loc.get("en", {}).get("stringUnit", {}).get("value", source)
        loc["en"] = {"stringUnit": {"state": "translated", "value": english}}

    data["sourceLanguage"] = "en"
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
    print("xcstrings source ->", data["sourceLanguage"], "| keys:", len(data["strings"]))

    # Xcode project: English is now the development region.
    pbx = ROOT / "Sorot/Sorot.xcodeproj/project.pbxproj"
    text = pbx.read_text()
    text = text.replace("developmentRegion = id;", "developmentRegion = en;")
    text = text.replace("knownRegions = (\n\t\t\t\ten,\n\t\t\t\tid,\n\t\t\t\tBase,\n\t\t\t);",
                        "knownRegions = (\n\t\t\t\ten,\n\t\t\t\tid,\n\t\t\t\tBase,\n\t\t\t);")
    pbx.write_text(text)
    print("developmentRegion ->", "en" if "developmentRegion = en;" in text else "unchanged")


if __name__ == "__main__":
    main()
