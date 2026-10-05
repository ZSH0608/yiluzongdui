#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
文件名 : collect_heat.py
功能   : 采集球员讨论度（微博热搜 + 抖音热榜），输出 heat_record 表 INSERT 语句
数据源 : 微博热搜 https://weibo.com/ajax/side/hotSearch
         抖音热榜 https://www.iesdouyin.com/web/api/v2/hotsearch/billboard/word/
说明   : ① 需在赛事进行期间运行（当前热榜不含世界杯内容，采到的是实时热榜）
         ② 需将球员名映射为中文关键词（PLAYER_KEYS 已内置部分热门球员）
         ③ 输出 SQL 供手动执行：python3 tools/collect_heat.py > /tmp/heat.sql
"""
import json, urllib.request, datetime

# 热门球员 -> (player_id, nation_id, 中文关键词)
PLAYER_KEYS = [
    (842, 33, '姆巴佩'), (946, 37, '梅西'), (919, 36, '哈兰德'),
    (1154, 45, '贝林厄姆'), (747, 29, '亚马尔'), (1047, 41, 'C罗'),
    (1153, 45, '凯恩'),
]

HEADERS = {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'}


def fetch_json(url):
    req = urllib.request.Request(url, headers=HEADERS)
    return json.loads(urllib.request.urlopen(req, timeout=10).read().decode('utf-8'))


def get_weibo_hot():
    """微博热搜：返回 [(词条, 热度值)]"""
    data = fetch_json('https://weibo.com/ajax/side/hotSearch')
    return [(it['word'], it.get('num', 0)) for it in data.get('data', {}).get('realtime', [])]


def get_douyin_hot():
    """抖音热榜：返回 [词条]"""
    data = fetch_json('https://www.iesdouyin.com/web/api/v2/hotsearch/billboard/word/')
    return [it['word'] for it in data.get('word_list', [])]


def main():
    today = datetime.date.today().isoformat()
    try:
        weibo = get_weibo_hot()
        douyin = get_douyin_hot()
    except Exception as e:
        print(f'-- 采集失败: {e}')
        return

    print('-- 表15 heat_record 讨论度（自动采集，日期 %s）' % today)
    for pid, nid, kw in PLAYER_KEYS:
        wb = sum(1 for w, _ in weibo if kw in w)
        dy = sum(1 for w in douyin if kw in w)
        # 中国热度：微博出现次数*30 + 抖音出现次数*20（归一化到 0-100 的简单模型）
        china = min(100, wb * 30 + dy * 20)
        global_heat = round(china * 0.9, 2)
        print("INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) "
              "VALUES (%d,%d,'%s',%.2f,%.2f,%d,%d,%.2f,NOW());" % (pid, nid, today, china, global_heat, wb, dy, global_heat))


if __name__ == '__main__':
    main()
