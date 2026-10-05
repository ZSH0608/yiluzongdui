#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
文件名 : download_flags.py
功能   : 从 flagcdn.com 下载 48 支参赛队国旗，并更新 nation.flag 字段
数据源 : https://flagcdn.com (基于 FIFA code → ISO 映射)
用法   : python3 tools/download_flags.py
"""
import csv, os, urllib.request

SRC = '/tmp/fwc2026/teams.csv'
OUT_DIR = os.path.join(os.path.dirname(__file__), '..', 'public', 'assets', 'uploads', 'flags')

# FIFA code → ISO(flagcdn) 映射
FIFA_ISO = {
    'MEX': 'mx', 'RSA': 'za', 'KOR': 'kr', 'CZE': 'cz', 'CAN': 'ca', 'BIH': 'ba',
    'QAT': 'qa', 'SUI': 'ch', 'BRA': 'br', 'MAR': 'ma', 'HAI': 'ht', 'SCO': 'gb-sct',
    'USA': 'us', 'PAR': 'py', 'AUS': 'au', 'TUR': 'tr', 'GER': 'de', 'CUW': 'cw',
    'CIV': 'ci', 'ECU': 'ec', 'NED': 'nl', 'JPN': 'jp', 'SWE': 'se', 'TUN': 'tn',
    'BEL': 'be', 'EGY': 'eg', 'IRN': 'ir', 'NZL': 'nz', 'ESP': 'es', 'CPV': 'cv',
    'KSA': 'sa', 'URU': 'uy', 'FRA': 'fr', 'SEN': 'sn', 'IRQ': 'iq', 'NOR': 'no',
    'ARG': 'ar', 'ALG': 'dz', 'AUT': 'at', 'JOR': 'jo', 'POR': 'pt', 'COD': 'cd',
    'UZB': 'uz', 'COL': 'co', 'ENG': 'gb-eng', 'CRO': 'hr', 'GHA': 'gh', 'PAN': 'pa',
}

os.makedirs(OUT_DIR, exist_ok=True)

with open(SRC, encoding='utf-8') as f:
    teams = list(csv.DictReader(f))

sql_lines = []
for t in teams:
    fifa = t['fifa_code']
    iso = FIFA_ISO.get(fifa, fifa.lower())
    url = f'https://flagcdn.com/{iso}.svg'
    dest = os.path.join(OUT_DIR, f'{fifa}.svg')
    try:
        urllib.request.urlretrieve(url, dest)
        rel = f'assets/uploads/flags/{fifa}.svg'
        sql_lines.append(f"UPDATE `nation` SET `flag`='{rel}' WHERE `id`={t['team_id']};")
        print(f'OK  {fifa} ({iso})')
    except Exception as e:
        print(f'FAIL {fifa}: {e}')

with open('/tmp/update_flags.sql', 'w', encoding='utf-8') as f:
    f.write('\n'.join(sql_lines) + '\n')
print(f'\n已下载 {len(sql_lines)} 面国旗 → {OUT_DIR}')
print('SQL 更新脚本: /tmp/update_flags.sql')
