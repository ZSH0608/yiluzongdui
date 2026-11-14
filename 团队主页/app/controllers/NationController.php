<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the nation list and detail controller.
 */

class NationController extends Controller
{
    /** 球队列表（按小组） */
    public function index()
    {
        $nationModel = new NationModel();
        $groupModel  = new GroupModel();
        $groups      = $groupModel->getAll();
        $nations     = [];
        foreach ($groups as $g) {
            $nations[$g['group_name']] = $nationModel->getByGroup($g['id']);
        }
        $this->render('front/nation/index', [
            'title'   => '参赛球队',
            'groups'  => $groups,
            'nations' => $nations,
        ]);
    }

    /** 球队详情 + 阵容 */
    public function detail($id = 0)
    {
        $nationModel = new NationModel();
        $nation      = $nationModel->findById((int)$id);
        if (!$nation) {
            $this->redirect(View::url('nation', 'index'));
        }
        $playerModel = new PlayerModel();
        $players     = $playerModel->getByNation((int)$id);

        $this->render('front/nation/detail', [
            'title'   => $nation['name_cn'],
            'nation'  => $nation,
            'players' => $players,
        ]);
    }
}
