"""Add a Swift file to the Xcode project: file reference, group, build file, sources phase."""
import hashlib
import pathlib
import re
import sys

PBX = pathlib.Path("/root/sorot/Sorot/Sorot.xcodeproj/project.pbxproj")
TESTS_GROUP_MARK = "SorotTests"


def make_id(seed):
    return hashlib.sha1(seed.encode()).hexdigest()[:24].upper()


def add(name, target_name="SorotTests"):
    text = PBX.read_text()
    if f"/* {name} */ = {{isa = PBXFileReference" in text:
        print(f"{name} already referenced")
        return False

    file_ref = make_id("ref:" + name)
    build_file = make_id("build:" + name)

    # 1. PBXBuildFile
    anchor = "/* Begin PBXBuildFile section */\n"
    entry = f"\t\t{build_file} /* {name} in Sources */ = {{isa = PBXBuildFile; fileRef = {file_ref} /* {name} */; }};\n"
    text = text.replace(anchor, anchor + entry, 1)

    # 2. PBXFileReference
    anchor = "/* Begin PBXFileReference section */\n"
    entry = (f"\t\t{file_ref} /* {name} */ = {{isa = PBXFileReference; "
             f"lastKnownFileType = sourcecode.swift; path = {name}; sourceTree = \"<group>\"; }};\n")
    text = text.replace(anchor, anchor + entry, 1)

    # 3. Group children. Find the SorotTests group block and append the child.
    group_match = re.search(r"(\w+) /\* SorotTests \*/ = \{\s*isa = PBXGroup;\s*children = \((.*?)\);", text, re.S)
    if not group_match:
        print("SorotTests group not found")
        return False
    group_id = group_match.group(1)
    children = group_match.group(2)
    new_children = children.rstrip() + f"\n\t\t\t\t{file_ref} /* {name} */,\n\t\t\t"
    text = text[:group_match.start(2)] + new_children + text[group_match.end(2):]

    # 4. Sources build phase of the target that compiles tests.
    target_match = re.search(
        r"(\w+) /\* " + target_name + r" \*/ = \{\s*isa = PBXNativeTarget;(.*?)\n\t\t\};", text, re.S)
    if not target_match:
        print(f"{target_name} target not found")
        return False
    phases = re.findall(r"(\w+) /\* Sources \*/", target_match.group(2))
    for phase_id in phases:
        phase_re = re.compile(
            r"(" + phase_id + r" /\* Sources \*/ = \{\s*isa = PBXSourcesBuildPhase;.*?files = \()(.*?)(\);)", re.S)
        phase_match = phase_re.search(text)
        if phase_match:
            body = phase_match.group(2).rstrip() + f"\n\t\t\t\t{build_file} /* {name} in Sources */,\n\t\t\t"
            text = text[:phase_match.start(2)] + body + text[phase_match.end(2):]
            break

    PBX.write_text(text)
    print(f"added {name} to {target_name} (ref {file_ref}, build {build_file})")
    return True


if __name__ == "__main__":
    sys.exit(0 if add(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else "SorotTests") else 1)
