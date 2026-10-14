<?php
/**
 * 文件名: ChartController.php
 * 功能  : 数据可视化控制器（ECharts JSON 接口 + 数据大屏）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class ChartController extends Controller
{
    /** 数据大屏 */
    public function screen()
    {
        $this->render('front/chart/screen', [
            'title'           => '数据大屏',
            'analysisFilters' => (new MatchAnalysisModel())->filters(),
        ]);
    }

    /** 两张图共用比赛范围：只统计已结束比赛，小组筛选只命中小组赛。 */
    public function analysis()
    {
        $stage = $_GET['stage'] ?? '';
        $group = $_GET['group'] ?? '0';
        if (!is_string($stage) || !is_string($group) || !ctype_digit($group) || strlen($stage) > 30) {
            http_response_code(400);
            $this->json(['code' => 1, 'message' => '筛选参数无效']);
        }
        try {
            $this->json(['code' => 0, 'data' => (new MatchAnalysisModel())->summarize($stage, (int)$group)]);
        } catch (Throwable $e) {
            http_response_code(500);
            $this->json(['code' => 1, 'message' => '暂时无法读取比赛统计，请稍后重试']);
        }
    }

    /** 小组积分榜（横向条形图） */
    public function standing()
    {
        $standingModel = new StandingModel();
        $rows = $standingModel->getAllWithNation();
        $categories = [];
        $points = [];
        foreach ($rows as $r) {
            $categories[] = $r['group_name'] . '组·' . $r['name_cn'];
            $points[] = (int)$r['points'];
        }
        $this->json(['code' => 0, 'data' => [
            'categories' => $categories,
            'series'     => [['name' => '积分', 'data' => $points]],
        ]]);
    }

    /** 球员身价榜（默认 TOP10 倒序；可通过 ids 追加球员） */
    public function market()
    {
        $playerModel = new PlayerModel();
        $ids = isset($_GET['ids']) ? array_filter(array_map('intval', explode(',', (string)$_GET['ids']))) : [];
        $rows = $ids ? $playerModel->getByIdsOrdered($ids) : $playerModel->getTopMarketValue(10);
        $items = [];
        foreach ($rows as $r) {
            $items[] = [
                'id'           => (int)$r['id'],
                'name'         => $r['name'],
                'name_cn'      => Translate::player($r['name']),
                'nation_name'  => $r['nation_name'] ?? '',
                'market_value' => (float)$r['market_value'],
                'avatar'       => View::playerAvatar($r['id']),
            ];
        }
        // ECharts 类目轴自下而上，倒序传入使身价最高者显示在顶部
        $items = array_reverse($items);
        $this->json(['code' => 0, 'data' => [
            'items'  => $items,
            'series' => [['name' => '身价(万欧)', 'data' => array_column($items, 'market_value')]],
        ]]);
    }

    /** 身价榜「添加球员」选择面板数据（中文名） */
    public function playerOptions()
    {
        $q = trim((string)($_GET['q'] ?? ''));
        $playerModel = new PlayerModel();
        // 中文关键词：先取一批高身价球员再按译名过滤；英文关键词走 SQL LIKE
        $isCn = $q !== '' && preg_match('/[\x{4e00}-\x{9fff}]/u', $q);
        $rows = $isCn
            ? $playerModel->getTopMarketValue(200)
            : $playerModel->searchForPicker($q, 60);

        $list = [];
        foreach ($rows as $r) {
            $nameCn = Translate::player($r['name']);
            if ($isCn && mb_strpos($nameCn, $q) === false && mb_strpos($r['nation_name'] ?? '', $q) === false) {
                continue;
            }
            $list[] = [
                'id'           => (int)$r['id'],
                'name_cn'      => $nameCn,
                'nation_name'  => $r['nation_name'] ?? '',
                'market_value' => (float)$r['market_value'],
                'avatar'       => View::playerAvatar($r['id']),
            ];
            if (count($list) >= 40) {
                break;
            }
        }
        $this->json(['code' => 0, 'data' => $list]);
    }

    /** 雷达图「添加球队」选择面板 */
    public function nationOptions()
    {
        $nationModel = new NationModel();
        $rows = $nationModel->findAll('1=1', [], 'fifa_rank ASC');
        $list = [];
        foreach ($rows as $r) {
            $list[] = [
                'id'      => (int)$r['id'],
                'name_cn' => $r['name_cn'],
                'flag'    => View::flagSrc($r['flag'], $r['name_cn']),
            ];
        }
        $this->json(['code' => 0, 'data' => $list]);
    }

    /** 赞助商行业分布（饼图） */
    public function sponsor()
    {
        $sponsorModel = new SponsorModel();
        $rows = $sponsorModel->getIndustryStats();
        $categories = [];
        $data = [];
        foreach ($rows as $r) {
            $categories[] = $r['industry'];
            $data[] = ['name' => $r['industry'], 'value' => (int)$r['cnt']];
        }
        $this->json(['code' => 0, 'data' => [
            'categories' => $categories,
            'series'     => $data,
        ]]);
    }

    /** 球员热度趋势（折线图） */
    public function heat()
    {
        $playerId = (int)($_GET['player'] ?? 842);
        $heatModel = new HeatModel();
        $rows = $heatModel->getByPlayer($playerId);
        $playerModel = new PlayerModel();
        $player = $playerModel->findById($playerId);
        $categories = [];
        $china = [];
        $global = [];
        foreach ($rows as $r) {
            $categories[] = $r['stat_date'];
            $china[] = (float)$r['china_heat'];
            $global[] = (float)$r['global_heat'];
        }
        $this->json(['code' => 0, 'data' => [
            'title'      => $player ? $player['name'] : '球员',
            'categories' => $categories,
            'series'     => [
                ['name' => '中国热度', 'data' => $china],
                ['name' => '全球热度', 'data' => $global],
            ],
        ]]);
    }

    /** 球队实力雷达图（默认空；由前端传入 ids 后绘制对比） */
    public function radar()
    {
        $ids = isset($_GET['ids']) ? array_filter(array_map('intval', explode(',', (string)$_GET['ids']))) : [];
        $indicator = [
            ['name' => 'FIFA排名得分', 'max' => 100],
            ['name' => '近期胜率(%)', 'max' => 100],
            ['name' => '场均进球', 'max' => 4],
            ['name' => '阵容身价', 'max' => 100],
        ];
        if (!$ids) {
            $this->json(['code' => 0, 'data' => ['indicator' => $indicator, 'series' => []]]);
        }

        $nationModel   = new NationModel();
        $standingModel = new StandingModel();
        $playerModel   = new PlayerModel();
        $standings = $standingModel->getAllWithNation();
        $standMap = [];
        foreach ($standings as $s) {
            $standMap[$s['nation_id']] = $s;
        }
        $marketMap = [];
        foreach ($playerModel->getNationMarketSums() as $m) {
            $marketMap[$m['nation_id']] = (float)$m['total'];
        }

        $nameMap = [];
        $raw = [];
        $marketVals = [];
        foreach ($ids as $id) {
            $n = $nationModel->findById($id);
            if (!$n) {
                continue;
            }
            $nameMap[$id] = $n['name_cn'];
            $s = $standMap[$id] ?? null;
            $rank = (int)$n['fifa_rank'];
            $fifaScore = $rank ? round(100 * (49 - $rank) / 48, 1) : 0;
            $winRate   = $s && $s['played'] ? round($s['win'] / $s['played'] * 100, 1) : 0;
            $goalsPer  = $s && $s['played'] ? round($s['goals_for'] / $s['played'], 2) : 0;
            $market    = $marketMap[$id] ?? 0;
            $marketVals[] = $market;
            $raw[$id] = ['fifa' => $fifaScore, 'winRate' => $winRate, 'goalsPer' => $goalsPer, 'market' => $market];
        }

        if (!$marketVals) {
            $this->json(['code' => 0, 'data' => ['indicator' => $indicator, 'series' => []]]);
        }
        $maxM = max($marketVals);
        $minM = min($marketVals);
        $rangeM = ($maxM - $minM) ?: 1;

        $series = [];
        foreach ($ids as $id) {
            if (!isset($raw[$id])) {
                continue;
            }
            $r = $raw[$id];
            $marketScore = round(($r['market'] - $minM) / $rangeM * 100, 1);
            $series[] = [
                'name'  => $nameMap[$id],
                'value' => [$r['fifa'], $r['winRate'], $r['goalsPer'], $marketScore],
            ];
        }
        $this->json(['code' => 0, 'data' => ['indicator' => $indicator, 'series' => $series]]);
    }

    /** 竞彩赔率（柱状图，按玩法对比主胜/平/客胜） */
    public function odds()
    {
        $matchId = (int)($_GET['match'] ?? 104);
        $oddsModel = new OddsModel();
        $rows = $oddsModel->getByMatch($matchId);
        $categories = [];
        $home = [];
        $draw = [];
        $away = [];
        foreach ($rows as $r) {
            $categories[] = strtoupper($r['play_type']);
            $home[] = (float)$r['home_odds'];
            $draw[] = (float)$r['draw_odds'];
            $away[] = (float)$r['away_odds'];
        }
        $this->json(['code' => 0, 'data' => [
            'categories' => $categories,
            'series'     => [
                ['name' => '主胜', 'data' => $home],
                ['name' => '平局', 'data' => $draw],
                ['name' => '客胜', 'data' => $away],
            ],
        ]]);
    }
}
