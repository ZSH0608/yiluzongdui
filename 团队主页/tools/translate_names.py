#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
文件名 : translate_names.py
功能   : 将全部俱乐部名(450)与球员名(1248)翻译为中文，输出 translate_data.json
数据源 : Google 免费翻译端点 translate.googleapis.com (client=gtx)
用法   : python3 tools/translate_names.py
"""
import csv, urllib.request, urllib.parse, json, time, os

SRC = '/tmp/fwc2026/squads_and_players.csv'
OUT = os.path.join(os.path.dirname(__file__), '..', 'app', 'core', 'translate_data.json')


def gtrans(text):
    url = ('https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=zh-CN&dt=t&q='
           + urllib.parse.quote(text))
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
    data = json.loads(urllib.request.urlopen(req, timeout=15).read().decode('utf-8'))
    return ''.join(seg[0] for seg in data[0] if seg and seg[0])


def translate_list(items, label):
    result = {}
    for i, it in enumerate(items):
        for attempt in range(3):
            try:
                result[it] = gtrans(it)
                break
            except Exception:
                time.sleep(1.5 * (attempt + 1))
        else:
            result[it] = it  # 失败则保留原文
        if (i + 1) % 25 == 0:
            print(f'{label} {i+1}/{len(items)}', flush=True)
        time.sleep(0.12)
    return result


def main():
    players = list(csv.DictReader(open(SRC, encoding='utf-8')))
    clubs = sorted(set(p['club_team'] for p in players))
    names = sorted(set(p['player_name'] for p in players))
    print(f'开始翻译：俱乐部 {len(clubs)} 个，球员 {len(names)} 个', flush=True)

    club_map = translate_list(clubs, '俱乐部')
    name_map = translate_list(names, '球员')

    with open(OUT, 'w', encoding='utf-8') as f:
        json.dump({'club': club_map, 'player': name_map}, f, ensure_ascii=False, indent=0)
    print(f'完成，已写入 {OUT}')


if __name__ == '__main__':
    main()
