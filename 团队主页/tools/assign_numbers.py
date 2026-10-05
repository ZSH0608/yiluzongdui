#!/usr/bin/env python3
# 球衣号占位生成：按名单顺序 1-26（数据源无真实球衣号，此为占位，真实号码需采集）
import csv, collections, sys
players = list(csv.DictReader(open('/tmp/fwc2026/squads_and_players.csv', encoding='utf-8')))
by_team = collections.OrderedDict()
for p in players:
    by_team.setdefault(p['team_id'], []).append(p['player_id'])
for tid, pids in by_team.items():
    for i, pid in enumerate(pids, 1):
        print(f"UPDATE `player` SET `number`='{i}' WHERE `id`={pid};")
