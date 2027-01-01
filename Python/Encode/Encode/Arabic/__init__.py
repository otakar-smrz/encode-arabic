#!/usr/bin/env python3

"""Encode Arabic"""

__version__   = "1.4.1"
__license__   = "GPL"
__copyright__ = "2026"
__author__    = "Otakar Smrz"
__contact__   = "https://github.com/otakar-smrz"
__homepage__  = "https://github.com/otakar-smrz/encode-arabic"

import subprocess
import codecs

def arabic(code, mode, data=b"", *opts):
    arabic = subprocess.Popen([code, mode] + list(opts),
                              stdin=subprocess.PIPE,
                              stdout=subprocess.PIPE)
    (data, errs) = arabic.communicate(data)
    return data

# notations are written as text, the other encodings as bytes

def encode(mode, text, *opts):
    data = arabic('encode', mode, text.encode('utf-8'), *opts)
    return data.decode('utf-8') if mode.lower() in NOTATIONS else data

def decode(mode, data, *opts):
    if mode.lower() in NOTATIONS:
        data = data.encode('utf-8')
    return arabic('decode', mode, data, *opts).decode('utf-8')

NOTATIONS = [
    'arabtex', 'lagally', 'tex',
    'zdmg', 'arabtex_zdmg', 'arabtex-zdmg',
    'buckwalter', 'tim',
    'habash', 'soudi', 'hsb',
    'parkinson', 'dil',
    ]

MODES = NOTATIONS + [
    'winarabic', 'cp1256', 'windows_1256', 'windows-1256',
    'isoarabic', 'iso_8859_6', 'iso-8859-6',
    'macarabic',
    'macfarsi',
    'dosarabic', 'cp864',
    'dosfarsi', 'cp1006',
    'asmo449',
    'isiri3342',
    ]

# Python has the methods text.encode(mode) and data.decode(mode) for bytes only,
# and for notations it asks to use codecs.encode(text, mode) and codecs.decode(text, mode)

codecs.register(
    lambda mode:
    codecs.CodecInfo(name=mode,
                     encode=lambda text, errors='strict': (encode(mode, text), len(text)),
                     decode=lambda data, errors='strict': (decode(mode, data), len(data)),
                     incrementalencoder=codecs.IncrementalEncoder,
                     incrementaldecoder=codecs.IncrementalDecoder,
                     streamwriter=codecs.StreamWriter,
                     streamreader=codecs.StreamReader,
                     _is_text_encoding=mode.lower() not in NOTATIONS)
    if mode.lower() in MODES else None
    )
