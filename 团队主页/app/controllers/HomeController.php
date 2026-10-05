<?php
/**
 * 文件名: HomeController.php
 * 功能  : 首页控制器（团队简介 + 数据概览 + 最新资讯）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class HomeController extends Controller
{
    /**
     * 首页
     */
    public function index()
    {
        $teamModel   = new TeamModel();
        $team        = $teamModel->findById(1);
        $memberModel = new MemberModel();
        $members     = $memberModel->getByTeam(1);
        $newsModel   = new NewsModel();
        $news        = $newsModel->getPublished(1, 5, $total);

        $nationModel = new NationModel();
        $playerModel = new PlayerModel();
        $matchModel  = new MatchModel();
        $goalModel   = new GoalModel();
        $stats = [
            'nations' => $nationModel->count(),
            'players' => $playerModel->count(),
            'matches' => $matchModel->count(),
            'goals'   => $goalModel->count(),
        ];

        $this->render('front/home/index', [
            'title'   => '一路纵队 - 世界杯团队主页',
            'team'    => $team,
            'members' => $members,
            'news'    => $news,
            'stats'   => $stats,
        ]);
    }
}
