#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
文件名 : generate_avatars.py
功能   : 为全部球员生成「中文姓氏/首字」头像（SVG），人人有图
说明   : 优先用 translate_data.json 的中文名首字；未翻译则用英文名首字母
用法   : python3 tools/generate_avatars.py
"""
import csv, os, json

SRC = '/tmp/fwc2026/squads_and_players.csv'
OUT = os.path.join(os.path.dirname(__file__), '..', 'public', 'assets', 'uploads', 'avatars')
DATA = os.path.join(os.path.dirname(__file__), '..', 'app', 'core', 'translate_data.json')

PALETTE = ['#0b3d2e', '#1f6f54', '#2e7d32', '#00695c', '#0277bd', '#4527a0',
           '#6a1b9a', '#ad1457', '#c62828', '#e65100', '#f57f17', '#283593']

os.makedirs(OUT, exist_ok=True)

# 加载中文名
zh = {}
if os.path.exists(DATA):
    zh = json.load(open(DATA, encoding='utf-8')).get('player', {})


def svg_char(c):
    return c[:1] if c else '?'


def main():
    players = list(csv.DictReader(open(SRC, encoding='utf-8')))
    n = 0
    for p in players:
        pid = int(p['player_id'])
        cname = zh.get(p['player_name'], p['player_name'])
        ch = svg_char(cname)
        color = PALETTE[pid % len(PALETTE)]
        svg = ('<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100">'
               f'<circle cx="50" cy="50" r="50" fill="{color}"/>'
               f'<text x="50" y="54" font-size="42" font-weight="bold" fill="#ffffff" '
               'font-family="PingFang SC, Microsoft YaHei, sans-serif" '
               f'text-anchor="middle" dominant-baseline="middle">{ch}</text></svg>')
        with open(os.path.join(OUT, f'{pid}.svg'), 'w', encoding='utf-8') as f:
            f.write(svg)
        n += 1
    print(f'已生成 {n} 个球员头像 -> {OUT}')


if __name__ == '__main__':
    main()
