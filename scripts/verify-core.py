#!/usr/bin/env python3
"""Prove the pure core on Linux.

Copies Core/ and Tools/ into a scratch dir, applies the two small Linux shims
(CoreGraphics geometry types, a CryptoKit stand-in), generates a runner from the
XCTest files, and executes every case. This is the gate CI cannot run for you on
a Mac-less host.

    python3 scripts/verify-core.py
"""
import pathlib
import re
import shutil
import subprocess
import sys

REPO = pathlib.Path(__file__).resolve().parent.parent
APP = REPO / "Sorot/Sorot"
SCRATCH = pathlib.Path("/tmp/sorot-verify")

SHIM = """
import Foundation

#if canImport(CoreGraphics)
#else
public typealias CGFloat = Double
public struct CGPoint: Equatable {
    public var x: CGFloat, y: CGFloat
    public init(x: CGFloat, y: CGFloat) { self.x = x; self.y = y }
}
public struct CGSize: Equatable {
    public var width: CGFloat, height: CGFloat
    public init(width: CGFloat, height: CGFloat) { self.width = width; self.height = height }
}
public struct CGRect: Equatable {
    public var origin: CGPoint, size: CGSize
    public init(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) {
        origin = CGPoint(x: x, y: y); size = CGSize(width: width, height: height)
    }
    public var minX: CGFloat { origin.x }
    public var minY: CGFloat { origin.y }
    public var midY: CGFloat { origin.y + size.height / 2 }
    public var width: CGFloat { size.width }
    public var height: CGFloat { size.height }
}
#endif

extension String {
    var removingPercentEncodingShim: String { self }
}
"""

# A minimal SHA-256 and MD5 so DataTools compiles without CryptoKit.
CRYPTO_SHIM = pathlib.Path(__file__).resolve().parent / "crypto_shim.swift"

RUNNER_HEAD = r"""import Foundation

var failures = 0
var checks = 0

func eq<T: Equatable>(_ got: T, _ want: T, _ label: String = "") {
    checks += 1
    if got != want { failures += 1; print("FAIL \\(label): got \\(got) want \\(want)") }
}

func nilCheck<T>(_ got: T?, _ label: String = "") {
    checks += 1
    if got != nil { failures += 1; print("FAIL \\(label): expected nil") }
}

func eqTrue(_ got: Bool, _ label: String = "") {
    checks += 1
    if !got { failures += 1; print("FAIL \\(label): expected true") }
}

func eqFalse(_ got: Bool, _ label: String = "") {
    checks += 1
    if got { failures += 1; print("FAIL \(label): expected false") }
}

func gt<T: Comparable>(_ lhs: T, _ rhs: T, _ label: String = "") {
    checks += 1
    if !(lhs > rhs) { failures += 1; print("FAIL \(label): \(lhs) !> \(rhs)") }
}

func lt<T: Comparable>(_ lhs: T, _ rhs: T, _ label: String = "") {
    checks += 1
    if !(lhs < rhs) { failures += 1; print("FAIL \(label): \(lhs) !< \(rhs)") }
}

func gte<T: Comparable>(_ lhs: T, _ rhs: T, _ label: String = "") {
    checks += 1
    if !(lhs >= rhs) { failures += 1; print("FAIL \(label): \(lhs) !>= \(rhs)") }
}

func lte<T: Comparable>(_ lhs: T, _ rhs: T, _ label: String = "") {
    checks += 1
    if !(lhs <= rhs) { failures += 1; print("FAIL \(label): \(lhs) !<= \(rhs)") }
}
"""


def shimmed(path: pathlib.Path) -> str:
    text = path.read_text()
    text = text.replace("import CoreGraphics", "import Foundation")
    text = text.replace("import CryptoKit", "")
    text = text.replace("SHA256.hash(data: Data(", "CryptoShim.sha256(Data(")
    text = text.replace("Insecure.MD5.hash(data: Data(", "CryptoShim.md5(Data(")
    text = text.replace(
        "String(localized: String.LocalizationValue(titleKey))", "titleKey"
    )
    return text


def build_runner(test_files) -> str:
    parts = [RUNNER_HEAD]
    calls = []
    for path in test_files:
        raw = path.read_text()
        body = re.sub(r"^import .*$", "", raw, flags=re.M)
        class_name = re.search(r"final class (\w+): XCTestCase", body).group(1)
        # Keep the class as a normal type and call it as an instance. Properties
        # stay instance state, so nothing collides across files in one runner.
        body = body.replace("@testable import Sorot", "")
        body = re.sub(r"final class (\w+): XCTestCase \{", r"final class \1 {", body)
        body = re.sub(r"func (test_\w+)\(\) \{", r"func \1_() {", body)
        body = body.replace("XCTAssertEqual(", "eq(")
        body = body.replace("XCTAssertGreaterThanOrEqual(", "gte(")
        body = body.replace("XCTAssertLessThanOrEqual(", "lte(")
        body = body.replace("XCTAssertGreaterThan(", "gt(")
        body = body.replace("XCTAssertLessThan(", "lt(")
        body = body.replace("XCTAssertNil(", "nilCheck(")
        body = body.replace("XCTAssertTrue(", "eqTrue(")
        body = body.replace("XCTAssertFalse(", "eqFalse(")
        body = re.sub(r",\s*accuracy:\s*[0-9.]+", "", body)
        parts.append(f"// --- {path.name}")
        parts.append(body)
        for fn in re.findall(r"func (test_\w+)\(\)", raw):
            calls.append((class_name, fn))

    for cls, fn in calls:
        parts.append(f"{cls}().{fn}_()")
    parts.append('')
    parts.append('print("checks: \\(checks), failures: \\(failures)")')
    parts.append("exit(failures == 0 ? 0 : 1)")
    return "\n".join(parts)


def main() -> int:
    if shutil.which("swiftc") is None:
        print("swiftc not found. Install the Swift toolchain for this platform.")
        return 2
    if not CRYPTO_SHIM.exists():
        print(f"missing {CRYPTO_SHIM}")
        return 2

    if SCRATCH.exists():
        shutil.rmtree(SCRATCH)
    SCRATCH.mkdir(parents=True)

    for folder in ("Core", "Tools"):
        for source in sorted((APP / folder).glob("*.swift")):
            (SCRATCH / source.name).write_text(shimmed(source))

    (SCRATCH / "shim.swift").write_text(SHIM)
    shutil.copy(CRYPTO_SHIM, SCRATCH / "crypto_shim.swift")
    tests = sorted((APP.parent / "SorotTests").glob("*Tests.swift"))
    if not tests:
        print("no test files found")
        return 2
    (SCRATCH / "main.swift").write_text(build_runner(tests))

    build = subprocess.run(
        ["swiftc", "-o", str(SCRATCH / "run")] + sorted(str(p) for p in SCRATCH.glob("*.swift")),
        capture_output=True, text=True, cwd=SCRATCH,
    )
    errors = [line for line in build.stderr.splitlines() if "error:" in line]
    if errors:
        print("\n".join(errors[:20]))
        return 1

    result = subprocess.run([str(SCRATCH / "run")], capture_output=True, text=True)
    print(result.stdout.strip())
    return result.returncode


if __name__ == "__main__":
    sys.exit(main())
