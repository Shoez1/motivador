import sys
from pathlib import Path

sys.path.insert(0, r"C:\Users\Matheus\AppData\Local\Temp\opencode\swiftcheck")

from tree_sitter import Language, Parser
import tree_sitter_swift

base = Path(r"X:\Projetos\APKs\motivador\IOS\Motivador")
files = sorted(base.rglob("*.swift"))
language = Language(tree_sitter_swift.language())
parser = Parser(language)

problems = 0
for path in files:
    source = path.read_bytes()
    tree = parser.parse(source)
    stack = [tree.root_node]
    errors = []
    while stack:
        node = stack.pop()
        if node.type == "ERROR" or node.is_missing:
            errors.append(node)
        stack.extend(node.children)
    if errors:
        problems += 1
        print(f"\n{path.relative_to(base)}")
        for node in errors[:10]:
            start = node.start_point
            snippet = source[node.start_byte:node.end_byte].decode("utf-8", "replace")[:80]
            print(f"  line {start[0] + 1}: {node.type} -> {snippet!r}")
    else:
        print(f"OK {path.relative_to(base)}")

print(f"\n{len(files)} files parsed, {problems} with parser errors")
sys.exit(1 if problems else 0)
