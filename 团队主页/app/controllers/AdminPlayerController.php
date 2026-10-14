<?php
/**
 * 文件名: AdminPlayerController.php
 * 功能  : 后台球员管理（增删改查）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class AdminPlayerController extends AdminController
{
    /** 球员列表（分页 + 球员名/球队名搜索） */
    public function index()
    {
        $this->auth();
        $page = max(1, (int)($_GET['page'] ?? 1));
        $pageSize = 20;
        $q = trim((string)($_GET['q'] ?? ''));
        if (mb_strlen($q) > 40) {
            $q = mb_substr($q, 0, 40);
        }
        $playerModel = new PlayerModel();
        $players = $playerModel->getAllWithNation($page, $pageSize, $total, $q);
        $this->render('admin/player/index', [
            'title'    => '球员管理',
            'players'  => $players,
            'page'     => $page,
            'pageSize' => $pageSize,
            'total'    => $total,
            'q'        => $q,
        ], 'layouts/admin');
    }

    /** 新增球员 */
    public function add()
    {
        $this->auth();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $playerModel = new PlayerModel();
            $playerModel->insert($this->postData());
            $this->redirect(View::url('adminPlayer', 'index'));
        }
        $nationModel = new NationModel();
        $this->render('admin/player/form', ['title' => '添加球员', 'nations' => $nationModel->findAll('1=1', [], 'name_cn ASC'), 'player' => null], 'layouts/admin');
    }

    /** 编辑球员 */
    public function edit($id = 0)
    {
        $this->auth();
        $playerModel = new PlayerModel();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $playerModel->update($this->postData(), 'id = ?', [(int)$id]);
            $this->redirect(View::url('adminPlayer', 'index'));
        }
        $nationModel = new NationModel();
        $player = $playerModel->findById((int)$id);
        $this->render('admin/player/form', ['title' => '编辑球员', 'nations' => $nationModel->findAll('1=1', [], 'name_cn ASC'), 'player' => $player], 'layouts/admin');
    }

    /** 删除球员 */
    public function delete($id = 0)
    {
        $this->auth();
        $playerModel = new PlayerModel();
        $playerModel->delete('id = ?', [(int)$id]);
        $this->redirect(View::url('adminPlayer', 'index'));
    }

    /** 收集表单数据 */
    private function postData()
    {
        return [
            'nation_id'    => (int)($_POST['nation_id'] ?? 0),
            'name'         => trim($_POST['name'] ?? ''),
            'number'       => trim($_POST['number'] ?? '') ?: null,
            'position'     => trim($_POST['position'] ?? ''),
            'age'          => (int)($_POST['age'] ?? 0) ?: null,
            'height'       => trim($_POST['height'] ?? ''),
            'club'         => trim($_POST['club'] ?? ''),
            'market_value' => (float)($_POST['market_value'] ?? 0) ?: null,
            'created_at'   => date('Y-m-d H:i:s'),
        ];
    }
}
