<?php
/**
 * 文件名: AdminStandingController.php
 * 功能  : 后台积分榜管理（查看 + 自动重算）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class AdminStandingController extends AdminController
{
    /** 积分榜列表 */
    public function index()
    {
        $this->auth();
        $standingModel = new StandingModel();
        $standings = $standingModel->getAllWithNation();
        $this->render('admin/standing/index', ['title' => '积分榜管理', 'standings' => $standings], 'layouts/admin');
    }

    /** 根据比赛结果重算小组积分榜 */
    public function recalc()
    {
        $this->auth();
        $matchModel = new MatchModel();
        $matches = $matchModel->getAllWithNames("m.stage = '小组赛'", []);

        $nationModel = new NationModel();
        $groupMap = [];
        foreach ($nationModel->findAll() as $n) {
            $groupMap[$n['id']] = $n['group_id'];
        }

        $stats = [];
        foreach ($matches as $m) {
            $h = (int)$m['home_nation_id'];
            $a = (int)$m['away_nation_id'];
            $hs = (int)$m['home_score'];
            $as = (int)$m['away_score'];
            foreach ([$h, $a] as $t) {
                $stats[$t] = $stats[$t] ?? ['played' => 0, 'win' => 0, 'draw' => 0, 'loss' => 0, 'gf' => 0, 'ga' => 0];
            }
            $stats[$h]['played']++; $stats[$a]['played']++;
            $stats[$h]['gf'] += $hs; $stats[$h]['ga'] += $as;
            $stats[$a]['gf'] += $as; $stats[$a]['ga'] += $hs;
            if ($hs > $as) { $stats[$h]['win']++; $stats[$a]['loss']++; }
            elseif ($as > $hs) { $stats[$a]['win']++; $stats[$h]['loss']++; }
            else { $stats[$h]['draw']++; $stats[$a]['draw']++; }
        }

        $standingModel = new StandingModel();
        $standingModel->delete('1=1');
        foreach ($stats as $tid => $s) {
            if (!isset($groupMap[$tid])) {
                continue;
            }
            $standingModel->insert([
                'group_id'       => $groupMap[$tid],
                'nation_id'      => $tid,
                'played'         => $s['played'],
                'win'            => $s['win'],
                'draw'           => $s['draw'],
                'loss'           => $s['loss'],
                'goals_for'      => $s['gf'],
                'goals_against'  => $s['ga'],
                'goal_diff'      => $s['gf'] - $s['ga'],
                'points'         => $s['win'] * 3 + $s['draw'],
            ]);
        }
        $this->redirect(View::url('adminStanding', 'index'));
    }
}
