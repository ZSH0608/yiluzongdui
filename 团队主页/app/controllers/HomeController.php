<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the home page controller.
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

        $this->render('front/home/index', [
            'title'   => '一路纵队 - 世界杯团队主页',
            'team'    => $team,
            'members' => $members,
            'news'    => $news,
        ]);
    }
}
