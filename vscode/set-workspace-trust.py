#!/usr/bin/env python3
"""Manage VS Code's Workspace Trust folders from the command line (macOS).

VS Code keeps the trusted-folder list in ~/.vscode-shared/sharedStorage/state.vscdb
(SQLite, table ItemTable, key content.trust.model.key). There is no settings.json
key for it, and the same key in User/globalStorage/state.vscdb is NOT read
(checked on VS Code 1.149). A trusted folder trusts everything under it.

VS Code must be fully quit: a running instance holds its own copy of the list.
Every write backs the database up first, beside it.

Usage:
  set-workspace-trust.py --list
  set-workspace-trust.py ~/p/github.com/me ~/work      add folders
  set-workspace-trust.py --remove ~/old                remove folders
  set-workspace-trust.py --replace ~/p/github.com/me   replace the whole list
"""
import argparse
import json
import os
import shutil
import sqlite3
import subprocess
import sys
import time
from urllib.parse import quote

DB = os.path.expanduser("~/.vscode-shared/sharedStorage/state.vscdb")
KEY = "content.trust.model.key"


def vscode_running():
    return subprocess.run(["pgrep", "-f", "/MacOS/Code"], capture_output=True).returncode == 0


def entry(path):
    return {"trusted": True,
            "uri": {"$mid": 1, "fsPath": path, "external": "file://" + quote(path),
                    "path": path, "scheme": "file"}}


def read(con):
    row = con.execute("select value from ItemTable where key = ?", (KEY,)).fetchone()
    info = json.loads(row[0]) if row else {}
    return [u["uri"]["path"] for u in info.get("uriTrustInfo", []) if u.get("trusted")]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("folders", nargs="*")
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--list", action="store_true", help="print the trusted folders")
    mode.add_argument("--remove", action="store_true", help="remove the folders instead of adding them")
    mode.add_argument("--replace", action="store_true", help="make the folders the whole list")
    args = ap.parse_args()

    if not os.path.exists(DB):
        sys.exit(f"{DB} not found: open VS Code once first")
    con = sqlite3.connect(DB)
    current = read(con)
    if args.list or not args.folders:
        print("\n".join(current) or "(no trusted folders)")
        return
    if vscode_running():
        sys.exit("VS Code is running: quit it (Cmd+Q) and try again")

    folders = [os.path.realpath(os.path.expanduser(f)).rstrip("/") for f in args.folders]
    if args.replace:
        new = list(dict.fromkeys(folders))
    elif args.remove:
        new = [p for p in current if p not in folders]
    else:
        new = current + [f for f in folders if f not in current]

    shutil.copy2(DB, f"{DB}.bak-{time.strftime('%Y%m%d%H%M%S')}")
    value = json.dumps({"uriTrustInfo": [entry(p) for p in new]}, separators=(",", ":"))
    con.execute("insert or replace into ItemTable(key, value) values (?, ?)", (KEY, value))
    con.commit()
    print("\n".join(read(con)) or "(no trusted folders)")


if __name__ == "__main__":
    main()
