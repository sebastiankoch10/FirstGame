# Recorded sound effects from the Sonniss GDC Game Audio Bundles (K63, 14.12.2026).
# Licence (https://sonniss.com/gdc-bundle-license, v2.0 of 27.08.2026): royalty-free, commercial use in games without
# attribution; the sounds must not be passed on as sound effects (single files in a public place), and must not be
# used to train AI. The project repository is private (user 14.12.2026). Raw downloads stay outside git.
#
#   python Audio/Sources/sonniss.py index            reads the table of contents of every archive part (only the
#                                                     central directory, by HTTP range requests) into the cache
#   python Audio/Sources/sonniss.py find <words...>  lists members whose path holds all words (case ignored)
#
# fetch(part, member) loads one member out of a remote archive part without downloading the part (range requests),
# cached under %LOCALAPPDATA%\FirstGame-Audio\sonniss\.
import io, json, os, sys, threading, urllib.parse, urllib.request, zipfile, hashlib
from concurrent.futures import ThreadPoolExecutor

CACHE = os.path.join(os.environ["LOCALAPPDATA"], "FirstGame-Audio", "sonniss")
UA = {"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) sfx-fetch"}
D = "https://downloads.sonniss.com/"; M = "https://ftpmirror.your.org/pub/misc/"
def _q(base, s): return base + urllib.parse.quote(s)
# 2015 to 2020 come from the mirror at your.org (linked on the Sonniss page as MIRROR #1; no rate limit), 2021 to 2024
# from Sonniss itself. 2015 is one archive there.
PARTS = ([_q(D, "Sonniss.com-GDC2024-GameAudioBundle%dof9.zip" % i) for i in range(1, 10)] +
         [_q(D, "Sonniss.com-GDC2023-GameAudioBundle%dof14.zip" % i) for i in range(1, 15)] +
         [_q(M + "sonniss2020/", "Sonniss.com - GDC 2020 - Game Audio Bundle Part%dof14.zip" % i) for i in range(1, 15)] +
         [_q(M + "sonniss2019/", "Sonniss.com - GDC 2019 - Game Audio Bundle Part %dof8.zip" % i) for i in range(1, 9)] +
         [_q(M + "sonniss2018/", "Sonniss.com - GDC 2018 - Game Audio Bundle Part %dof8.zip" % i) for i in range(1, 9)] +
         [_q(M + "sonniss2017/", "Sonniss.com - GDC 2017 - Game Audio Bundle Part %dof9.zip" % i) for i in range(1, 10)] +
         [_q(M + "sonniss2016/", "Sonniss.com - GDC 2016- Game Audio Bundle Part %dof6.zip" % i) for i in range(1, 7)] +
         [M + "sonniss/sonniss.zip"])


class HttpFile(io.RawIOBase):
    """A remote file read through HTTP range requests (seekable, read-only)."""
    def __init__(self, url):
        self.url, self.pos = url, 0
        r = urllib.request.urlopen(urllib.request.Request(url, headers=dict(UA, Range="bytes=0-0")), timeout=60)
        self.size = int(r.headers["Content-Range"].split("/")[1]); r.read()
    def readable(self): return True
    def seekable(self): return True
    def tell(self): return self.pos
    def seek(self, off, whence=0):
        self.pos = off if whence == 0 else self.pos + off if whence == 1 else self.size + off
        return self.pos
    def readinto(self, b):
        n = min(len(b), self.size - self.pos)
        if n <= 0: return 0
        for attempt in range(4):
            try:
                req = urllib.request.Request(self.url, headers=dict(UA, Range="bytes=%d-%d" % (self.pos, self.pos + n - 1)))
                data = urllib.request.urlopen(req, timeout=120).read(); break
            except Exception:
                if attempt == 3: raise
        b[:len(data)] = data; self.pos += len(data); return len(data)


def _open(url, buf=1 << 18): return zipfile.ZipFile(io.BufferedReader(HttpFile(url), buffer_size=buf))


def index():
    os.makedirs(CACHE, exist_ok=True); out = os.path.join(CACHE, "index.json")
    old = json.load(open(out, encoding="utf-8")) if os.path.exists(out) else {}
    lock = threading.Lock()
    def one(url):
        if isinstance(old.get(url), list): return
        try:
            z = _open(url, 1 << 16)
            rows = [[i.filename, i.file_size, i.compress_size] for i in z.infolist() if not i.is_dir()]
        except Exception as e:
            rows = {"error": repr(e)[:200]}
        with lock: old[url] = rows
    with ThreadPoolExecutor(2) as ex: list(ex.map(one, PARTS))
    json.dump(old, open(out, "w", encoding="utf-8"), ensure_ascii=False)
    bad = [u for u, r in old.items() if isinstance(r, dict)]
    print("parts", len(old), "members", sum(len(r) for r in old.values() if isinstance(r, list)), "failed", len(bad))
    for u in bad: print("FAILED", urllib.parse.unquote(u.rsplit("/", 1)[1]), old[u]["error"])


def members():
    for url, rows in json.load(open(os.path.join(CACHE, "index.json"), encoding="utf-8")).items():
        if isinstance(rows, list):
            for name, size, csize in rows: yield url, name, size


def fetch(url, member):
    """Path of the cached copy of one archive member (loaded on first use)."""
    key = hashlib.sha1((url + "|" + member).encode("utf-8")).hexdigest()[:16]
    path = os.path.join(CACHE, "files", key + os.path.splitext(member)[1].lower())
    if not os.path.exists(path):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        data = _open(url).read(member)
        open(path + ".part", "wb").write(data); os.replace(path + ".part", path)
    return path


if __name__ == "__main__":
    if sys.argv[1] == "index": index()
    elif sys.argv[1] == "find":
        w = [x.lower() for x in sys.argv[2:]]
        for url, name, size in members():
            if all(x in name.lower() for x in w): print("%7d kB  %s" % (size // 1024, name))
