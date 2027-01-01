#!/usr/bin/env python3
"""The Python interface calls the executables, both as functions and as codecs."""
import codecs, sys
sys.path.insert(0, sys.argv[1])
import Encode.Arabic as arabic

def fails(error, function, *args):
    try:
        function(*args)
    except error:
        return True

# notations are text
text = "أَهلًا وَسَهلًا"
assert arabic.decode("tex", "'ahlaN wa-sahlaN") == codecs.decode("'ahlaN wa-sahlaN", "tex") == text
assert arabic.encode("buckwalter", text) == codecs.encode(text, "buckwalter") == "OahlFA wasahlFA"
assert arabic.encode("Habash", text) == "ÂahlãA wasahlãA"
assert arabic.decode("tex", "kitAb\nqalam", "--lines") == "كِتَاب\nقَلَم\n"
for mode in "buckwalter tim habash soudi hsb parkinson dil".split():
    assert arabic.decode(mode, arabic.encode(mode, "كتاب")) == "كتاب", mode
assert fails(AttributeError, arabic.decode, "tex", b"kitAb")
assert fails(LookupError, "kitAb".encode, "tex")

# the other encodings are bytes
for mode in "winarabic cp1256 isoarabic iso-8859-6 macarabic macfarsi asmo449 isiri3342".split():
    data = arabic.encode(mode, "كتاب")
    assert isinstance(data, bytes) and len(data) == 4, mode
    assert arabic.decode(mode, data) == "كتاب", mode
assert "كتاب".encode("winarabic") == "كتاب".encode("cp1256") == b"\xdf\xca\xc7\xc8"
assert b"\xdf\xca\xc7\xc8".decode("winarabic") == "كتاب"
assert fails(TypeError, arabic.decode, "winarabic", "كتاب")

for mode in arabic.MODES:
    codecs.lookup(mode)
print("python: passed")
