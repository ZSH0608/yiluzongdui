<?php
/**
 * 文件名: NationController.php
 * 功能  : 球队控制器（球队列表/详情 + 阵容）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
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
