#!/usr/bin/env python3
"""The Python interface calls the executables, both as functions and as codecs."""
import codecs, sys
sys.path.insert(0, sys.argv[1])
import Encode.Arabic as arabic

text = "أَهلًا وَسَهلًا"
assert arabic.decode("tex", "'ahlaN wa-sahlaN") == b"'ahlaN wa-sahlaN".decode("tex") == text
assert arabic.encode("buckwalter", text) == text.encode("buckwalter") == b"OahlFA wasahlFA"
assert text.encode("habash").decode("utf-8") == "ÂahlãA wasahlãA"
assert arabic.decode("tex", b"kitAb\nqalam", "--lines") == "كِتَاب\nقَلَم\n"
for mode in arabic.MODES:
    codecs.lookup(mode)
for mode in "buckwalter tim habash parkinson cp1256 winarabic isoarabic iso-8859-6 macarabic macfarsi asmo449 isiri3342".split():
    assert arabic.decode(mode, arabic.encode(mode, "كتاب")) == "كتاب", mode
print("python: passed")
