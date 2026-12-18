#!/usr/bin/env python3
"""起卦並對照帛書本。

起卦方式（二選一）：
  數字法（預設）：python3 cast.py 123 456 789
      第一個數除以 8 的餘數得下卦，第二個數除以 8 的餘數得上卦（餘 0 當 8），
      卦數用先天數：乾1 兌2 離3 震4 巽5 坎6 艮7 坤8。
      第三個數除以 6 的餘數得動爻（餘 0 當 6），由下往上數。
      只有一個動爻。這是傅佩榮著作中介紹的數字占法，細節請以原書核對。
  大衍筮法：python3 cast.py --yarrow
      用電腦模擬蓍草的三變，每爻得 6/7/8/9；6 和 9 是動爻。
      依據的是通行本〈繫辭〉的大衍章。帛書本〈繫辭〉沒有這一章，所以這不是帛書的方法。

輸出本卦（若有動爻也輸出之卦）。每卦列出帛書卦名與帛書卦序、通行本卦名與通行本卦序，
以及上下卦在帛書中的名稱。
"""
import random
import sys

# 三畫卦：由下往上的爻（1=陽，0=陰）
TRI = {
    "乾": (1, 1, 1), "兌": (1, 1, 0), "離": (1, 0, 1), "震": (1, 0, 0),
    "巽": (0, 1, 1), "坎": (0, 1, 0), "艮": (0, 0, 1), "坤": (0, 0, 0),
}
XIANTIAN = ["坤", "乾", "兌", "離", "震", "巽", "坎", "艮"]  # 索引 = 餘數（0 當 8，即坤）
BOSHU_TRI = {"乾": "鍵", "坤": "川", "艮": "根", "兌": "奪", "坎": "贛", "離": "羅", "震": "辰", "巽": "筭"}

# 通行本卦序：(卦名, 上卦, 下卦, 帛書卦名)
KW = [
    ("乾", "乾", "乾", "鍵"), ("坤", "坤", "坤", "川"), ("屯", "坎", "震", "屯"), ("蒙", "艮", "坎", "蒙"),
    ("需", "坎", "乾", "襦"), ("訟", "乾", "坎", "訟"), ("師", "坤", "坎", "師"), ("比", "坎", "坤", "比"),
    ("小畜", "巽", "乾", "少𧺝"), ("履", "乾", "兌", "禮"), ("泰", "坤", "乾", "泰"), ("否", "乾", "坤", "婦"),
    ("同人", "乾", "離", "同人"), ("大有", "離", "乾", "大有"), ("謙", "坤", "艮", "嗛"), ("豫", "震", "坤", "餘"),
    ("隨", "兌", "震", "隋"), ("蠱", "艮", "巽", "箇"), ("臨", "坤", "兌", "林"), ("觀", "巽", "坤", "觀"),
    ("噬嗑", "離", "震", "筮嗑"), ("賁", "艮", "離", "蘩"), ("剝", "艮", "坤", "剝"), ("復", "坤", "震", "復"),
    ("无妄", "乾", "震", "无孟"), ("大畜", "艮", "乾", "泰蓄"), ("頤", "艮", "震", "頤"), ("大過", "兌", "巽", "泰過"),
    ("坎", "坎", "坎", "習贛"), ("離", "離", "離", "羅"), ("咸", "兌", "艮", "欽"), ("恒", "震", "巽", "恒"),
    ("遯", "乾", "艮", "掾"), ("大壯", "震", "乾", "泰壯"), ("晉", "離", "坤", "溍"), ("明夷", "坤", "離", "明夷"),
    ("家人", "巽", "離", "家人"), ("睽", "離", "兌", "乖"), ("蹇", "坎", "艮", "蹇"), ("解", "震", "坎", "解"),
    ("損", "艮", "兌", "損"), ("益", "巽", "震", "益"), ("夬", "兌", "乾", "夬"), ("姤", "乾", "巽", "狗"),
    ("萃", "兌", "坤", "卒"), ("升", "坤", "巽", "登"), ("困", "兌", "坎", "困"), ("井", "坎", "巽", "井"),
    ("革", "兌", "離", "勒"), ("鼎", "離", "巽", "鼎"), ("震", "震", "震", "辰"), ("艮", "艮", "艮", "根"),
    ("漸", "巽", "艮", "漸"), ("歸妹", "震", "兌", "歸妹"), ("豐", "震", "離", "豐"), ("旅", "離", "艮", "旅"),
    ("巽", "巽", "巽", "筭"), ("兌", "兌", "兌", "奪"), ("渙", "巽", "坎", "渙"), ("節", "坎", "兌", "節"),
    ("中孚", "巽", "兌", "中復"), ("小過", "震", "艮", "少過"), ("既濟", "坎", "離", "既濟"), ("未濟", "離", "坎", "未濟"),
]

# 帛書卦序的排法：八個上卦依序各領一組，每組第一卦上下卦相同（重卦），
# 其餘七卦的下卦照下卦序排，跳過已用過的那個
BOSHU_UPPER = ["乾", "艮", "坎", "震", "坤", "兌", "離", "巽"]
BOSHU_LOWER = ["乾", "坤", "艮", "兌", "坎", "離", "震", "巽"]


def boshu_order():
    order = []
    for up in BOSHU_UPPER:
        order.append((up, up))
        order += [(up, lo) for lo in BOSHU_LOWER if lo != up]
    return order


BOSHU_SEQ = {pair: i + 1 for i, pair in enumerate(boshu_order())}
BY_PAIR = {(u, l): (i + 1, name, bs) for i, (name, u, l, bs) in enumerate(KW)}
BY_LINES = {TRI[l] + TRI[u]: (u, l) for (u, l) in BY_PAIR}


def describe(lines):
    u, l = BY_LINES[tuple(lines)]
    kw_no, name, bs = BY_PAIR[(u, l)]
    return (f"帛書第{BOSHU_SEQ[(u, l)]}卦「{bs}」｜通行本第{kw_no}卦「{name}」｜"
            f"上{u}（帛書作{BOSHU_TRI[u]}）下{l}（帛書作{BOSHU_TRI[l]}）")


def draw(lines, moving):
    rows = []
    for i in range(5, -1, -1):
        sym = "━━━━━" if lines[i] else "━━ ━━"
        rows.append(f"  {sym}{'  ← 動' if i in moving else ''}")
    return "\n".join(rows)


POS = ["初", "二", "三", "四", "五", "上"]


def yao_name(i, yang):
    n = "九" if yang else "六"
    return f"{POS[i]}{n}" if i in (0, 5) else f"{n}{POS[i]}"


def yarrow_line(rng):
    total = 49
    remainders = []
    for _ in range(3):
        left = rng.randint(1, total - 2)
        right = total - left - 1  # 從右手那一堆取出一根，掛在指間
        r_left = left % 4 or 4
        r_right = right % 4 or 4
        remainders.append(r_left + r_right + 1)
        total -= remainders[-1]
    return total // 4  # 6、7、8 或 9


def main(argv):
    if argv and argv[0] == "--yarrow":
        rng = random.SystemRandom()
        vals = [yarrow_line(rng) for _ in range(6)]
        lines = [1 if v in (7, 9) else 0 for v in vals]
        moving = [i for i, v in enumerate(vals) if v in (6, 9)]
        print("大衍筮法，由下往上各爻的數：", vals)
    elif len(argv) == 3 and all(a.isdigit() for a in argv):
        a, b, c = map(int, argv)
        lo, up = XIANTIAN[a % 8], XIANTIAN[b % 8]
        mv = (c % 6) or 6
        lines = list(TRI[lo] + TRI[up])
        moving = [mv - 1]
        print(f"數字法：{a}÷8→下卦{lo}，{b}÷8→上卦{up}，{c}÷6→第{mv}爻動")
    else:
        print(__doc__)
        return 1
    print("\n本卦：" + describe(lines))
    print(draw(lines, moving))
    if moving:
        print("動爻：" + "、".join(yao_name(i, lines[i]) for i in moving))
        changed = [1 - v if i in moving else v for i, v in enumerate(lines)]
        print("之卦：" + describe(changed))
    else:
        print("沒有動爻：讀卦辭")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
