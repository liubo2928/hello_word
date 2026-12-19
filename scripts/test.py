import base64
import subprocess
import tempfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
source = (root / "site/index.html").read_bytes()
assert b"<h1>Hello World</h1>" in source
assert source.count(b"__REVISION__") == 1

with tempfile.TemporaryDirectory() as directory:
    page = Path(directory) / "index.html"

    def publish(action, content=b""):
        encoded = base64.b64encode(content).decode("ascii")
        subprocess.run(["bash", str(root / "scripts/publish.sh"), action,
                        directory, encoded], check=True)

    first = source.replace(b"__REVISION__", b"1" * 40)
    second = source.replace(b"__REVISION__", b"2" * 40)
    publish("install", first)
    assert page.read_bytes() == first
    publish("rollback")
    assert not page.exists()
    publish("install", first)
    publish("install", second)
    assert page.read_bytes() == second
    publish("rollback")
    assert page.read_bytes() == first
print("PASS: page, first deployment, upgrade and rollback")
