#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
文件名 : collect_odds.py
功能   : 采集中国体彩竞彩赔率，输出 betting_odds 表 INSERT 语句
数据源 : 体彩官方接口 https://webapi.sporttery.cn/gateway/jc/football/getMatchCalculatorV1.qry
说明   : ① 该接口需国内 IP，且仅返回【当前最新】赔率，无历史
         ② 因此需在赛事开赛前定时采集（cron / 每 6 小时）落库形成快照
         ③ 输出 SQL 供手动执行：python3 tools/collect_odds.py > /tmp/odds.sql
"""
import json, urllib.request, datetime

URL = 'https://webapi.sporttery.cn/gateway/jc/football/getMatchCalculatorV1.qry?poolCode=hhad,had&channel=c'
HEADERS = {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', 'Referer': 'https://www.sporttery.cn/'}


def main():
    req = urllib.request.Request(URL, headers=HEADERS)
    data = json.loads(urllib.request.urlopen(req, timeout=10).read().decode('utf-8'))
    now = datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    matches = data.get('value', {}).get('matchInfoList', [])
    print('-- 表16 betting_odds 赔率快照（采集时间 %s）' % now)
    print('-- 注意：接口返回的 matchId 需映射到本项目 match.id（可按对阵双方匹配）')
    for m in matches[:20]:
        for item in m.get('oddsList', []):
            print("INSERT INTO `betting_odds` (`match_id`,`play_type`,`home_odds`,`draw_odds`,`away_odds`,`goal_line`,`support_home`,`support_draw`,`support_away`,`snapshot_time`,`created_at`) "
                  "VALUES (%s,'%s',%s,%s,%s,'%s',NULL,NULL,NULL,'%s',NOW());"
                  % (m.get('matchId'), item.get('playType', 'had'),
                     item.get('homeOdds'), item.get('drawOdds'), item.get('awayOdds'),
                     item.get('goalLine', ''), now))


if __name__ == '__main__':
    main()
