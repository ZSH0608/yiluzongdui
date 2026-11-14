<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the group standing page controller.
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
