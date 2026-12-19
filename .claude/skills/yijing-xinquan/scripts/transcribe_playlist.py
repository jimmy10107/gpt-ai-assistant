#!/usr/bin/env python3
"""把《易經新詮》播放清單的每一支影片轉成文字稿（在你自己的電腦上跑）。

雲端機器下載 YouTube 會被要求驗證「不是機器人」，所以這個腳本要在一般家用網路的電腦上執行。

安裝（一次）：
    pip install yt-dlp faster-whisper opencc-python-reimplemented
    另外要裝 ffmpeg（macOS：brew install ffmpeg；Windows：winget install ffmpeg）

執行：
    python3 transcribe_playlist.py                 # 全部 94 支
    python3 transcribe_playlist.py --start 8 --end 20   # 只跑第 8～20 支（照播放清單順序）
    python3 transcribe_playlist.py --model small   # 電腦較慢時用小一點的模型

輸出：transcripts/NN_<videoId>.txt（繁體中文，每段前面有時間碼）。
已經轉好的影片會跳過，中斷後可以直接重跑。
轉好之後，把整個 transcripts 資料夾放進 repo 的
.claude/skills/yijing-xinquan/transcripts/（或傳給 Claude），Claude 會逐支讀過，
整理出每支影片的筆記，以及傅老師教的起卦、解卦方法。

速度參考：large-v3 在有 NVIDIA GPU 的電腦上，一小時的影片大約幾分鐘；只用 CPU 會慢很多，
建議改用 --model small 或 medium。總共約 42 小時的影片。
"""
import argparse
import pathlib
import subprocess
import sys

PLAYLIST = "https://www.youtube.com/playlist?list=PLvh1kerK7Rlvnq6GDNfgSIpFDE6d3FuY4"
# 給語音辨識的提示詞：讓卦名、術語比較容易辨識正確
PROMPT = ("傅佩榮講解《易經》。乾卦、坤卦、屯、蒙、需、訟、師、比、小畜、履、泰、否、同人、大有、謙、豫、"
          "隨、蠱、臨、觀、噬嗑、賁、剝、復、无妄、大畜、頤、大過、坎、離、咸、恒、遯、大壯、晉、明夷、"
          "家人、睽、蹇、解、損、益、夬。卦辭、爻辭、彖傳、象傳、文言傳、初九、九二、六三、上六、"
          "占卦、動爻、本卦、之卦、吉凶悔吝、无咎。")


def add_cuda_dlls():
    """Windows：讓 faster-whisper 找到用 pip 裝的 cuBLAS / cuDNN（nvidia-cublas-cu12、nvidia-cudnn-cu12）。"""
    if sys.platform != "win32":
        return
    import os
    import site
    for base in site.getsitepackages() + [site.getusersitepackages()]:
        for sub in ("cublas", "cudnn"):
            d = pathlib.Path(base) / "nvidia" / sub / "bin"
            if d.is_dir():
                os.add_dll_directory(str(d))
                os.environ["PATH"] = str(d) + os.pathsep + os.environ.get("PATH", "")


def playlist_ids():
    out = subprocess.run(["yt-dlp", "--flat-playlist", "--print", "%(id)s\t%(title)s", PLAYLIST],
                         check=True, capture_output=True, text=True).stdout
    return [line.split("\t", 1) for line in out.splitlines() if line.strip()]


def fmt(t):
    h, rem = divmod(int(t), 3600)
    m, s = divmod(rem, 60)
    return f"{h:d}:{m:02d}:{s:02d}"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--start", type=int, default=1)
    ap.add_argument("--end", type=int, default=999)
    ap.add_argument("--model", default="large-v3")
    ap.add_argument("--out", default="transcripts")
    args = ap.parse_args()

    add_cuda_dlls()
    from faster_whisper import WhisperModel
    try:
        import opencc
        to_trad = opencc.OpenCC("s2twp").convert
    except ImportError:
        to_trad = lambda s: s  # noqa: E731

    out = pathlib.Path(args.out)
    audio_dir = out / "_audio"
    audio_dir.mkdir(parents=True, exist_ok=True)
    model = WhisperModel(args.model, device="auto", compute_type="auto")

    for n, (vid, title) in enumerate(playlist_ids(), 1):
        if not args.start <= n <= args.end:
            continue
        txt = out / f"{n:02d}_{vid}.txt"
        if txt.exists():
            continue
        audio = audio_dir / f"{vid}.m4a"
        if not audio.exists():
            subprocess.run(["yt-dlp", "-f", "bestaudio[ext=m4a]/bestaudio", "-x", "--audio-format", "m4a",
                            "-o", str(audio_dir / "%(id)s.%(ext)s"), f"https://youtu.be/{vid}"], check=True)
        print(f"[{n}] 轉寫中：{title}", file=sys.stderr)
        segments, _ = model.transcribe(str(audio), language="zh", initial_prompt=PROMPT,
                                       vad_filter=True, beam_size=5)
        lines = [f"# {title}", f"# https://youtu.be/{vid}", ""]
        lines += [f"[{fmt(s.start)}] {to_trad(s.text.strip())}" for s in segments]
        txt.write_text("\n".join(lines) + "\n", encoding="utf-8")
        audio.unlink()  # 轉完就刪掉音檔，省空間


if __name__ == "__main__":
    main()
