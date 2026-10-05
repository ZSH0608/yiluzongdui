<?php
/**
 * 文件名: StandingController.php
 * 功能  : 积分榜控制器
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class StandingController extends Controller
{
    /** 小组积分榜 */
    public function index()
    {
        $groupModel    = new GroupModel();
        $groups        = $groupModel->getAll();
        $standingModel = new StandingModel();
        $standings     = [];
        foreach ($groups as $g) {
            $standings[$g['group_name']] = $standingModel->getGroupStanding($g['id']);
        }
        $this->render('front/standing/index', [
            'title'     => '积分榜',
            'groups'    => $groups,
            'standings' => $standings,
        ]);
    }
}
