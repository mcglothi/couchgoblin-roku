"""Writes a BrightScript file whose fixtureText(name) returns each src/fixtures/<name>.json as a string."""
import json, pathlib, sys

src, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
lines = ["function fixtureText(name as string) as string"]
for f in sorted(src.glob("*.json")):
    text = json.dumps(json.load(open(f)), separators=(",", ":"))
    # BrightScript string literals have a line-length-friendly limit; split into concatenated chunks.
    chunks = [text[i:i + 400].replace('"', '""') for i in range(0, len(text), 400)]
    lines.append('    if name = "%s" then' % f.stem)
    lines.append("        s = \"\"")
    lines += ['        s = s + "%s"' % c for c in chunks]
    lines.append("        return s")
    lines.append("    end if")
lines += ['    return ""', "end function", ""]
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text("\n".join(lines))
