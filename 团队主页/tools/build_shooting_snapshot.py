"""Build reproducible shooting statistics from a local, pinned upstream CSV snapshot.
Usage: python tools/build_shooting_snapshot.py
This does not connect to or modify MySQL.
"""
import csv
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'database' / 'chart-source'
matches = {}
for row in csv.DictReader((SOURCE / 'matches.csv').open(encoding='utf-8-sig')):
    if row['status'] != 'Completed':
        continue
    matches[row['match_id']] = {
        'date': row['date'], 'home': int(row['home_team_id']), 'away': int(row['away_team_id']),
        'home_score': int(row['home_score']), 'away_score': int(row['away_score']), 'teams': {}}
for row in csv.DictReader((SOURCE / 'match_team_stats.csv').open(encoding='utf-8-sig')):
    match = matches.get(row['match_id'])
    if match is None:
        continue
    team = int(row['team_id'])
    assert team in (match['home'], match['away']), 'Team not in match'
    assert str(team) not in match['teams'], 'Duplicate team/match row'
    if not row['total_shots'].strip() or not row['shots_on_target'].strip():
        continue
    shots, target = int(row['total_shots']), int(row['shots_on_target'])
    assert 0 <= target <= shots, 'Invalid shot counts'
    match['teams'][str(team)] = {'shots': shots, 'on_target': target}
result = {
    'source': {
        'repository': 'https://github.com/mominullptr/FIFA-World-Cup-2026-Dataset',
        'revision': (SOURCE / 'revision.txt').read_text(encoding='utf-8-sig').strip(),
        'label': '项目引用的第三方赛事数据集快照；非实时官方接口',
        'sha256': {name: hashlib.sha256((SOURCE / name).read_bytes()).hexdigest()
                   for name in ['matches.csv', 'match_team_stats.csv']},
    },
    'matches': matches,
}
dest = ROOT / 'data' / 'analysis' / 'shooting.json'
dest.parent.mkdir(parents=True, exist_ok=True)
dest.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
print(f'{len(matches)} matches; {sum(len(m["teams"]) for m in matches.values())} team-match rows')
