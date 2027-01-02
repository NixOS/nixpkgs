import nbformat
from nbclient import NotebookClient

nb = nbformat.v4.new_notebook()
nb.metadata.kernelspec = {
    "display_name": "Rust",
    "language": "rust",
    "name": "rust",
}
nb.cells = [nbformat.v4.new_code_cell('println!("{}", 2 + 3);')]

client = NotebookClient(
    nb, timeout=120, kernel_name="rust", resources={"metadata": {"path": "$TMPDIR"}}
)
client.execute()

outputs = nb.cells[0].outputs
text = ""
for o in outputs:
    if "text" in o:
        t = o["text"]
        text += "".join(t) if isinstance(t, list) else t
    if "data" in o:
        for v in o["data"].values():
            text += "".join(v) if isinstance(v, list) else str(v)
assert "5" in text, outputs
