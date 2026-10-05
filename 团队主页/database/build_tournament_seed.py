#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
文件名 : build_tournament_seed.py
功能   : 读取 2026 世界杯数据集(CSV)，生成 teams/nation/player/match/goal/standing 表的种子 SQL
数据源 : https://github.com/mominullptr/FIFA-World-Cup-2026-Dataset
输出   : /tmp/tournament_seed.sql
"""
import csv, datetime, collections

SRC = '/tmp/fwc2026'
OUT = '/tmp/tournament_seed.sql'

# 48 队英文名 -> 中文名
NAME_CN = {
    'Mexico': '墨西哥', 'South Africa': '南非', 'South Korea': '韩国', 'Czechia': '捷克',
    'Canada': '加拿大', 'Bosnia and Herzegovina': '波黑', 'Qatar': '卡塔尔', 'Switzerland': '瑞士',
    'Brazil': '巴西', 'Morocco': '摩洛哥', 'Haiti': '海地', 'Scotland': '苏格兰',
    'USA': '美国', 'Paraguay': '巴拉圭', 'Australia': '澳大利亚', 'Türkiye': '土耳其',
    'Germany': '德国', 'Curaçao': '库拉索', "Côte d'Ivoire": '科特迪瓦', 'Ecuador': '厄瓜多尔',
    'Netherlands': '荷兰', 'Japan': '日本', 'Sweden': '瑞典', 'Tunisia': '突尼斯',
    'Belgium': '比利时', 'Egypt': '埃及', 'IR Iran': '伊朗', 'New Zealand': '新西兰',
    'Spain': '西班牙', 'Cabo Verde': '佛得角', 'Saudi Arabia': '沙特阿拉伯', 'Uruguay': '乌拉圭',
    'France': '法国', 'Senegal': '塞内加尔', 'Iraq': '伊拉克', 'Norway': '挪威',
    'Argentina': '阿根廷', 'Algeria': '阿尔及利亚', 'Austria': '奥地利', 'Jordan': '约旦',
    'Portugal': '葡萄牙', 'Congo DR': '刚果民主共和国', 'Uzbekistan': '乌兹别克斯坦', 'Colombia': '哥伦比亚',
    'England': '英格兰', 'Croatia': '克罗地亚', 'Ghana': '加纳', 'Panama': '巴拿马',
}

# 阶段中文名
STAGE_CN = {
    'Group Stage': '小组赛', 'Round of 32': '32强', 'Round of 16': '16强',
    'Quarter-finals': '8强', 'Semi-finals': '半决赛', 'Third-place match': '季军赛', 'Final': '决赛',
}

# 位置中文
POS_CN = {'GK': '门将', 'DEF': '后卫', 'MID': '中场', 'FWD': '前锋'}

def esc(v):
    return str(v).replace('\\', '\\\\').replace("'", "''")

def read_csv(name):
    with open(f'{SRC}/{name}', encoding='utf-8') as f:
        return list(csv.DictReader(f))

teams = read_csv('teams.csv')
players = read_csv('squads_and_players.csv')
matches = read_csv('matches.csv')
events = read_csv('match_events.csv')
venues = read_csv('venues.csv')
stages = read_csv('tournament_stages.csv')

stage_cn = {s['stage_id']: STAGE_CN.get(s['stage_name'], s['stage_name']) for s in stages}
venue_map = {v['venue_id']: v['stadium_name'] for v in venues}
team_group = {t['team_id']: t['group_letter'] for t in teams}

lines = []
lines.append('-- ============================================================')
lines.append('-- 种子数据：2026 世界杯赛事数据（自动生成）')
lines.append('-- 数据来源: https://github.com/mominullptr/FIFA-World-Cup-2026-Dataset')
lines.append('-- ============================================================')

# 1. match_group 小组表（A~L 共 12 组）
lines.append('\n-- 表6 match_group 小组（A~L）')
letters = sorted({t['group_letter'] for t in teams})
for i, g in enumerate(letters, 1):
    lines.append(f"INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES ({i},'{g}',NOW());")

# 2. nation 球队表（48 队）
lines.append('\n-- 表4 nation 球队（48 队）')
group_id = {g: i+1 for i, g in enumerate(letters)}
for t in teams:
    cn = NAME_CN.get(t['team_name'], t['team_name'])
    gid = group_id[t['group_letter']]
    rank = int(t['fifa_ranking_pre_tournament'])
    lines.append(
        f"INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) "
        f"VALUES ({t['team_id']},'{esc(cn)}','{esc(t['team_name'])}','',{gid},'{esc(t['confederation'])}',{rank},'{esc(t['manager_name'])}',NOW());"
    )

# 3. player 球员表（1248 人）
lines.append('\n-- 表5 player 球员（1248 人，身价单位万欧元）')
for p in players:
    mv = p['market_value_eur'].strip()
    mv_wan = round(int(mv)/10000, 2) if mv.isdigit() else None
    mv_sql = f'{mv_wan}' if mv_wan is not None else 'NULL'
    # 年龄：2026 - 出生年
    age = None
    if p['date_of_birth'] and '-' in p['date_of_birth']:
        try:
            age = 2026 - int(p['date_of_birth'][:4])
        except ValueError:
            age = None
    age_sql = f'{age}' if age is not None else 'NULL'
    pos = POS_CN.get(p['position'], p['position'])
    height = p['height_cm'].strip()
    height_sql = f"'{height}'" if height else 'NULL'
    # number(球衣号码) 数据源无此字段，用 NULL 占位
    lines.append(
        f"INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) "
        f"VALUES ({p['player_id']},{p['team_id']},'{esc(p['player_name'])}',NULL,'{esc(pos)}',{age_sql},{height_sql},'{esc(p['club_team'])}',{mv_sql},NOW());"
    )

# 4. match 比赛表（104 场）
lines.append('\n-- 表7 match 比赛（104 场）')
for m in matches:
    gid = 'NULL'
    if m['stage_id'] == '1':  # 小组赛 -> 取主队所在组
        gid = group_id[team_group[m['home_team_id']]]
    stage = stage_cn.get(m['stage_id'], m['stage_id'])
    vname = venue_map.get(m['venue_id'], '')
    dt = f"{m['date']} {m['kickoff_time_utc']}:00"
    lines.append(
        f"INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) "
        f"VALUES ({m['match_id']},{gid},'{stage}',{m['home_team_id']},{m['away_team_id']},{m['home_score']},{m['away_score']},'{dt}','{esc(vname)}',2,NOW());"
    )

# 5. goal 进球记录（Goal=运动战 + Own Goal=乌龙，不含点球大战）
lines.append('\n-- 表9 goal 进球记录（射手榜，运动战+乌龙，不含点球大战）')
goal_count = 0
for e in events:
    if e['event_type'] == 'Goal':
        gt = '运动战'
        goal_count += 1
    elif e['event_type'] == 'Own Goal':
        gt = '乌龙'
        goal_count += 1
    else:
        continue
    lines.append(
        f"INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) "
        f"VALUES ({e['match_id']},{e['player_id']},{e['team_id']},{e['minute']},'{gt}',NOW());"
    )
print(f'[goal] 共 {goal_count} 条（运动战+乌龙）')

# 6. standing 积分榜（小组赛自算）
lines.append('\n-- 表8 standing 积分榜（小组赛 72 场自动计算）')
stats = collections.defaultdict(lambda: dict(p=0,w=0,d=0,l=0,gf=0,ga=0))
for m in matches:
    if m['stage_id'] != '1':
        continue
    h, a = m['home_team_id'], m['away_team_id']
    hs, as_ = int(m['home_score']), int(m['away_score'])
    for tid in (h, a):
        stats[tid].setdefault('p', 0)
    stats[h]['p'] += 1; stats[a]['p'] += 1
    stats[h]['gf'] += hs; stats[h]['ga'] += as_
    stats[a]['gf'] += as_; stats[a]['ga'] += hs
    if hs > as_:
        stats[h]['w'] += 1; stats[a]['l'] += 1
    elif as_ > hs:
        stats[a]['w'] += 1; stats[h]['l'] += 1
    else:
        stats[h]['d'] += 1; stats[a]['d'] += 1

for tid, s in sorted(stats.items(), key=lambda x: int(x[0])):
    gid = group_id[team_group[tid]]
    gd = s['gf'] - s['ga']
    pts = s['w']*3 + s['d']
    lines.append(
        f"INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) "
        f"VALUES ({gid},{tid},{s['p']},{s['w']},{s['d']},{s['l']},{s['gf']},{s['ga']},{gd},{pts});"
    )
print(f'[standing] 共 {len(stats)} 条')

# 额外：打印决赛信息与点球大战场次（供文档记录）
print('\n[info] 点球大战/加时场次 result_type 分布:')
rt = collections.Counter(m['result_type'] for m in matches)
for k, v in rt.most_common():
    print(f'  {k}: {v}')

with open(OUT, 'w', encoding='utf-8') as f:
    f.write('\n'.join(lines) + '\n')
print(f'\n[ok] 已生成 {OUT}')
