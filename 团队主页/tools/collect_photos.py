#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
文件名 : collect_photos.py
功能   : 下载球员照片（占位方案）
说明   : 公开免费源无「1248 名球员头像」的现成数据集，方案如下：
         ① 已实现：本地生成通用头像占位图 assets/uploads/avatars/default.svg
         ② 推荐真实来源：FotMob 图片 CDN
            https://images.fotmob.com/image_resources/playerimages/{fotmob_player_id}.png
            （需先用 FotMob API 把球员名映射到 fotmob_player_id）
         ③ 其它源：ESPN / Transfermarkt 均有反爬，不建议
用法   : 本脚本用「首字母头像服务」为热门球员生成带姓名首字母的头像
"""
import csv, urllib.request, urllib.parse, os

SRC = '/tmp/fwc2026/squads_and_players.csv'
OUT = os.path.join(os.path.dirname(__file__), '..', 'public', 'assets', 'uploads', 'avatars')

# 优先给热门球员生成带首字母的头像（ui-avatars.com，需联网）
HOT_IDS = {'842', '946', '919', '1154', '1153', '747', '1047', '839', '749', '215', '1210', '1150'}

os.makedirs(OUT, exist_ok=True)


def main():
    players = list(csv.DictReader(open(SRC, encoding='utf-8')))
    done = 0
    for p in players:
        if p['player_id'] not in HOT_IDS:
            continue
        name = p['player_name'].split()[0]  # 用名（首字）生成头像
        url = 'https://ui-avatars.com/api/?name=%s&size=128&background=0b3d2e&color=fff' % urllib.parse.quote(name)
        try:
            urllib.request.urlretrieve(url, os.path.join(OUT, '%s.png' % p['player_id']))
            done += 1
        except Exception:
            pass
    print('已为 %d 名热门球员生成头像（其余使用 default.svg 占位）' % done)


if __name__ == '__main__':
    import urllib.parse
    main()
