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

        $this->render('front/match/index', [
            'title'         => '赛程与对阵图',
            'groups'        => $groups,
            'groupMatches'  => $groupMatches,
            'bracketRounds' => $bracketRounds,
            'stages'        => $this->stages,
        ]);
    }

    /**
     * 构建淘汰赛对阵树：从决赛回溯，按真实晋级关系确定每轮对阵顺序
     * @return array stage => [match, ...]（已按"上→下"对阵顺序排好）
     */
    private function buildBracket($knockout)
    {
        // 点球大战胜者（数据集有点球比分，但 match 表未存，这里固定回填 4 场）
        $penaltyWinner = [75 => 'away', 76 => 'away', 86 => 'away', 96 => 'home'];

        $byStage = [];
        foreach ($knockout as $m) {
            // 确定胜者 nation_id
            if ($m['home_score'] > $m['away_score']) {
                $wid = $m['home_nation_id'];
            } elseif ($m['away_score'] > $m['home_score']) {
                $wid = $m['away_nation_id'];
            } elseif (isset($penaltyWinner[$m['id']])) {
                $wid = ($penaltyWinner[$m['id']] === 'away') ? $m['away_nation_id'] : $m['home_nation_id'];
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
        foreach ($byStage[$prevStage] as $pm) {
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
