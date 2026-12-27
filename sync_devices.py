#!/usr/bin/env python3
"""Merge device registrations posted by the capture page into devices.db.

The page posts each capture to a public relay topic (tried in RELAYS order);
GitHub Actions runs this every 5 minutes (and it can be run manually:
python3 sync_devices.py). Only captures with a valid UUID and matching VFP3
fingerprint are inserted.
"""
import datetime
import hashlib
import json
import os
import re
import sqlite3
import sys
import urllib.request

RELAYS = ["https://ntfy.adminforge.de", "https://ntfy.hostux.net"]
TOPIC = "lystvault-capture-7f3c9a1e5b2d4c68"
HERE = os.path.dirname(os.path.abspath(__file__))
DB = os.path.join(HERE, "devices.db")

SCHEMA = """CREATE TABLE IF NOT EXISTS devices (
  fp TEXT PRIMARY KEY,
  uuid TEXT NOT NULL,
  macs TEXT NOT NULL DEFAULT '',
  label TEXT NOT NULL DEFAULT '',
  added_at TEXT NOT NULL,
  raw TEXT NOT NULL
)"""

PLACEHOLDER_HEX = ("03000200040005000006000700080009", "00020003000400050006000700080009")


def now():
    return datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def valid_uuid(t):
    if not t:
        return False
    t = t.strip().upper()
    if len(t) < 8 or t == "NONE":
        return False
    h = "".join(c for c in t if c in "0123456789ABCDEF")
    if len(h) < 8 or not h.strip("0") or not h.strip("F"):
        return False
    return h not in PLACEHOLDER_HEX


def parse_device(text):
    fields = {}
    for line in text.splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        k = k.strip().upper()
        if k not in fields:
            fields[k] = v.strip()
    fp = fields.get("FP", "").lower()
    uuid = fields.get("UUID", "")
    if not re.fullmatch(r"[0-9a-f]{64}", fp):
        raise ValueError("bad FP")
    if not valid_uuid(uuid):
        raise ValueError("bad UUID")
    if hashlib.sha256(("VFP3|" + uuid.upper()).encode("ascii")).hexdigest() != fp:
        raise ValueError("FP does not match UUID")
    return {
        "fp": fp,
        "uuid": uuid,
        "macs": fields.get("MACS", ""),
        "label": fields.get("PCNAME", "")[:120],
        "raw": text,
    }


def relay_messages():
    for relay in RELAYS:
        try:
            req = urllib.request.Request(
                relay + "/" + TOPIC + "/json?poll=1&since=all",
                headers={"User-Agent": "LystVaultCapture/1.0"})
            with urllib.request.urlopen(req, timeout=30) as r:
                lines = r.read().decode("utf-8", "replace").splitlines()
        except Exception as ex:
            print("relay %s unavailable: %s" % (relay, ex), file=sys.stderr)
            continue
        for line in lines:
            try:
                ev = json.loads(line)
            except ValueError:
                continue
            if ev.get("event") != "message":
                continue
            att = ev.get("attachment")
            if att and att.get("url"):
                try:
                    with urllib.request.urlopen(att["url"], timeout=30) as r:
                        text = r.read(262144).decode("utf-8", "replace")
                except Exception as ex:
                    print("skipped attachment: %s" % ex, file=sys.stderr)
                    continue
            else:
                text = ev.get("message", "")
            yield text


def merge(db_path=DB, messages=None):
    con = sqlite3.connect(db_path)
    added = updated = 0
    try:
        con.execute(SCHEMA)
        for text in (relay_messages() if messages is None else messages):
            try:
                d = parse_device(text)
            except Exception as ex:
                print("skipped message: %s" % ex, file=sys.stderr)
                continue
            row = con.execute("SELECT uuid, macs, label, raw FROM devices WHERE fp=?", (d["fp"],)).fetchone()
            if row is None:
                con.execute(
                    "INSERT INTO devices(fp,uuid,macs,label,added_at,raw) VALUES(?,?,?,?,?,?)",
                    (d["fp"], d["uuid"], d["macs"], d["label"], now(), d["raw"]))
                added += 1
                print("registered %s (%s)" % (d["label"] or d["fp"][:12], d["uuid"]))
            elif row != (d["uuid"], d["macs"], d["label"] or row[2], d["raw"]):
                con.execute(
                    "UPDATE devices SET uuid=?, macs=?, label=?, raw=? WHERE fp=?",
                    (d["uuid"], d["macs"], d["label"] or row[2], d["raw"], d["fp"]))
                updated += 1
        con.commit()
    finally:
        con.close()
    print("sync done: %d new, %d updated" % (added, updated))
    return added, updated


if __name__ == "__main__":
    merge(sys.argv[1] if len(sys.argv) > 1 else DB)
