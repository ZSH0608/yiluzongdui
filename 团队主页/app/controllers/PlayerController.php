<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the player detail controller.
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
