<?php
/**
 * 文件名: PlayerController.php
 * 功能  : 球员控制器（球员列表/详情）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class PlayerController extends Controller
{
    /** 球员独立列表页已取消，跳转到球队页（球员通过球队阵容/射手榜进入） */
    public function index()
    {
        $this->redirect(View::url('nation', 'index'));
    }

    /** 球员详情 */
    public function detail($id = 0)
    {
        $playerModel = new PlayerModel();
        $player      = $playerModel->findById((int)$id);
        if (!$player) {
            $this->redirect(View::url('player', 'index'));
        }
        $nationModel = new NationModel();
        $nation      = $nationModel->findById($player['nation_id']);

        $this->render('front/player/detail', [
            'title'  => $player['name'],
            'player' => $player,
            'nation' => $nation,
        ]);
    }
}
