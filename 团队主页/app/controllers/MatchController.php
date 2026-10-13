<?php
/**
 * 文件名: MatchController.php
 * 功能  : 赛程与对阵图控制器（小组赛 + 完整淘汰赛对阵树）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-05
 * 版本  : v2.0
 */
class MatchController extends Controller
{
    /** 淘汰赛阶段（从左到右） */
    private $stages = ['32强', '16强', '8强', '半决赛', '决赛'];

    /** 赛程 + 对阵图 */
    public function index()
    {
        $matchModel = new MatchModel();
        $groupModel = new GroupModel();
        $groups     = $groupModel->getAll();

        // 小组赛（按组）
        $groupMatches = [];
        foreach ($groups as $g) {
            $groupMatches[$g['group_name']] = $matchModel->getGroupMatches($g['id']);
        }

        // 淘汰赛完整对阵树（按真实晋级关系回溯）
        $knockout      = $matchModel->getKnockout();
        $bracketRounds = $this->buildBracket($knockout);
        $thirdPlace = null;
        foreach ($knockout as $m) { if ($m['stage'] === '季军赛') { $thirdPlace = $m; } }

        $this->render('front/match/index', [
            'title'         => '赛程与对阵图',
            'groups'        => $groups,
            'groupMatches'  => $groupMatches,
            'bracketRounds' => $bracketRounds,
            'stages'        => $this->stages,
            'thirdPlace'    => $thirdPlace,
        ]);
    }

    /**
     * 构建淘汰赛对阵树：从决赛回溯，按真实晋级关系确定每轮对阵顺序
     * @return array stage => [match, ...]（已按"上→下"对阵顺序排好）
     */
    private function buildBracket($knockout)
    {
        // 比赛表未存点球比分：使用已匹配的快照并补充参考页确认的缺失值。
        $penalties = [];
        $file = fopen(APP_ROOT . '/database/chart-source/matches.csv', 'r');
        if ($file) {
            $header = fgetcsv($file, 0, ',', '"', '');
            while (($values = fgetcsv($file, 0, ',', '"', '')) !== false) {
                if (count($values) === count($header)) {
                    $row = array_combine($header, $values);
                    $penalties[(int)$row['match_id']] = $row;
                }
            }
            fclose($file);
        }
        // 2026-10-13 用户指定的 Bing 对阵页：瑞士 0(4) - 哥伦比亚 0(3)。
        // 此场在固定 CSV 中缺点球比分；按球队、阶段、日期和常规比分限定回填。

        $byStage = [];
        foreach ($knockout as $m) {
            $m['home_nation_id'] = (int)$m['home_nation_id'];
            $m['away_nation_id'] = (int)$m['away_nation_id'];
            $m['home_penalty'] = $m['away_penalty'] = null;
            $source = $penalties[(int)$m['id']] ?? null;
            if ($source && (int)$source['home_team_id'] === $m['home_nation_id']
                && (int)$source['away_team_id'] === $m['away_nation_id']
                && $source['date'] === substr($m['match_time'], 0, 10)
                && (int)$source['home_score'] === (int)$m['home_score']
                && (int)$source['away_score'] === (int)$m['away_score']
                && $source['home_penalty_score'] !== '' && $source['away_penalty_score'] !== '') {
                $m['home_penalty'] = (int)$source['home_penalty_score'];
                $m['away_penalty'] = (int)$source['away_penalty_score'];
            }
            if ($m['stage'] === '16强' && $m['home_name'] === '瑞士' && $m['away_name'] === '哥伦比亚'
                && substr($m['match_time'], 0, 10) === '2026-07-07'
                && (int)$m['home_score'] === 0 && (int)$m['away_score'] === 0) {
                $m['home_penalty'] = 4;
                $m['away_penalty'] = 3;
            }
            // 确定胜者 nation_id
            if ((int)$m['status'] !== 2) {
                $wid = null;
            } elseif ($m['home_score'] > $m['away_score']) {
                $wid = $m['home_nation_id'];
            } elseif ($m['away_score'] > $m['home_score']) {
                $wid = $m['away_nation_id'];
            } elseif ($m['home_penalty'] !== null && $m['home_penalty'] !== $m['away_penalty']) {
                $wid = $m['home_penalty'] > $m['away_penalty'] ? $m['home_nation_id'] : $m['away_nation_id'];
            } else {
                $wid = null;
            }
            $m['winner_id'] = $wid;
            $byStage[$m['stage']][] = $m;
        }

        $final = $byStage['决赛'][0] ?? null;
        if (!$final) {
            return [];
        }

        $rounds = [];
        $this->fillRound($final, $byStage, $rounds);
        return $rounds;
    }

    /**
     * 递归回溯：把某场比赛填入其阶段，并按"主队侧在前、客队侧在后"回溯两个 feeder
     */
    private function fillRound($match, $byStage, &$rounds)
    {
        $stageIndex = array_search($match['stage'], $this->stages);
        if ($stageIndex === false) {
            return;
        }
        $rounds[$match['stage']][] = $match;
        if ($stageIndex <= 0) {
            return; // 已到 32强
        }
        $prevStage = $this->stages[$stageIndex - 1];
        $homeFeeder = null;
        $awayFeeder = null;
        foreach ($byStage[$prevStage] ?? [] as $pm) {
            if ($pm['winner_id'] === $match['home_nation_id']) {
                $homeFeeder = $pm;
            }
            if ($pm['winner_id'] === $match['away_nation_id']) {
                $awayFeeder = $pm;
            }
        }
        if ($homeFeeder) {
            $this->fillRound($homeFeeder, $byStage, $rounds);
        }
        if ($awayFeeder) {
            $this->fillRound($awayFeeder, $byStage, $rounds);
        }
    }
}
