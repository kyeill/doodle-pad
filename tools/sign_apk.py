"""Sign an aligned APK with the key in signing/ (APK Signature Scheme v2, Android 7+).

    python tools/sign_apk.py unsigned.apk doodle-pad.apk

Runs on Kyle's PC so the key never goes to GitHub. No Java needed. Format:
https://source.android.com/docs/security/features/apksigning/v2
"""
import hashlib
import struct
import sys
from pathlib import Path

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding
from cryptography.hazmat.primitives.serialization import pkcs12

SIGNING = Path(__file__).resolve().parent.parent / "signing"
RSA_PKCS1_SHA256 = 0x0103
V2_ID = 0x7109871A
MAGIC = b"APK Sig Block 42"
CHUNK = 1 << 20


def lp(b):
    return struct.pack("<I", len(b)) + b


def digest(sections):
    chunks = []
    for s in sections:
        for i in range(0, len(s), CHUNK):
            c = s[i:i + CHUNK]
            chunks.append(hashlib.sha256(b"\xa5" + struct.pack("<I", len(c)) + c).digest())
    return hashlib.sha256(b"\x5a" + struct.pack("<I", len(chunks)) + b"".join(chunks)).digest()


def main(src, dst):
    apk = Path(src).read_bytes()
    eocd_at = apk.rfind(b"PK\x05\x06")
    cd_size, cd_at = struct.unpack_from("<II", apk, eocd_at + 12)
    if eocd_at < 0 or cd_at + cd_size != eocd_at:
        sys.exit("not a plain zip")
    if apk[cd_at - 16:cd_at] == MAGIC:
        sys.exit("already signed")
    entries, cd, eocd = apk[:cd_at], apk[cd_at:eocd_at], apk[eocd_at:]

    key, cert, _ = pkcs12.load_key_and_certificates(
        (SIGNING / "doodle-pad.p12").read_bytes(),
        (SIGNING / "password.txt").read_text().strip().encode())
    # The digest is taken with the directory offset still pointing at the signing block,
    # which sits exactly where the directory was, so the original footer is right as is.
    alg = struct.pack("<I", RSA_PKCS1_SHA256)
    signed = (lp(lp(alg + lp(digest([entries, cd, eocd]))))
              + lp(lp(cert.public_bytes(serialization.Encoding.DER)))
              + lp(b""))
    sig = key.sign(signed, padding.PKCS1v15(), hashes.SHA256())
    pub = key.public_key().public_bytes(
        serialization.Encoding.DER, serialization.PublicFormat.SubjectPublicKeyInfo)
    v2 = lp(lp(lp(signed) + lp(lp(alg + lp(sig))) + lp(pub)))

    pair = struct.pack("<QI", len(v2) + 4, V2_ID) + v2
    size = len(pair) + 8 + 16
    block = struct.pack("<Q", size) + pair + struct.pack("<Q", size) + MAGIC
    footer = eocd[:16] + struct.pack("<I", cd_at + len(block)) + eocd[20:]
    Path(dst).write_bytes(entries + block + cd + footer)
    print("signed", dst)


if __name__ == "__main__":
    main(*sys.argv[1:3])
