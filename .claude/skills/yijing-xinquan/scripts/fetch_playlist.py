#!/usr/bin/env python3
"""重新抓取《易經新詮》播放清單：標題、影片 ID、上架日期、說明欄。

用法：python3 fetch_playlist.py [playlist_id] > items.json
需要網路可連到 www.youtube.com。只讀取公開的清單頁與影片頁資料。
"""
import json
import sys
import time
import urllib.request

API = "https://www.youtube.com/youtubei/v1/"
CTX = {"client": {"clientName": "WEB", "clientVersion": "2.20241201.00.00", "hl": "zh-TW", "gl": "TW"}}
PLAYLIST = sys.argv[1] if len(sys.argv) > 1 else "PLvh1kerK7Rlvnq6GDNfgSIpFDE6d3FuY4"


def post(ep, body):
    req = urllib.request.Request(
        API + ep + "?prettyPrint=false",
        data=json.dumps({"context": CTX, **body}).encode(),
        headers={"Content-Type": "application/json"},
    )
    return json.load(urllib.request.urlopen(req, timeout=60))


def collect(o, key, out):
    if isinstance(o, dict):
        for k, v in o.items():
            if k == key:
                out.append(v)
            collect(v, key, out)
    elif isinstance(o, list):
        for x in o:
            collect(x, key, out)
    return out


def first(o, key):
    found = collect(o, key, [])
    return found[0] if found else None


items, seen = [], set()
data = post("browse", {"browseId": "VL" + PLAYLIST})
while True:
    for lock in collect(data, "lockupViewModel", []):
        vid = lock.get("contentId")
        if vid and vid not in seen:
            seen.add(vid)
            title = lock["metadata"]["lockupMetadataViewModel"]["title"]["content"]
            items.append({"id": vid, "title": title})
    conts = collect(data, "continuationCommand", [])
    if not conts:
        break
    data = post("browse", {"continuation": conts[-1]["token"]})

for it in items:
    for _ in range(3):
        try:
            d = post("next", {"videoId": it["id"]})
            it["description"] = (first(d, "attributedDescription") or {}).get("content", "")
            dt = first(d, "dateText")
            it["date"] = dt.get("simpleText") if dt else None
            break
        except Exception as e:  # network hiccup: retry
            print("retry", it["id"], e, file=sys.stderr)
            time.sleep(2)

json.dump(items, sys.stdout, ensure_ascii=False, indent=1)
print(f"\n{len(items)} videos", file=sys.stderr)
