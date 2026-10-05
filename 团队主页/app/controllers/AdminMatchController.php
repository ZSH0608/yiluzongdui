<?php
/**
 * 文件名: AdminMatchController.php
 * 功能  : 后台比赛管理（赛程录入、比分更新）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class AdminMatchController extends AdminController
{
    /** 比赛列表 */
    public function index()
    {
        $this->auth();
        $matchModel = new MatchModel();
        $matches = $matchModel->getAllWithNames('1=1', [], 'm.id DESC');
        $this->render('admin/match/index', ['title' => '比赛管理', 'matches' => $matches], 'layouts/admin');
    }

    /** 新增比赛 */
    public function add()
    {
        $this->auth();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $matchModel = new MatchModel();
            $matchModel->insert($this->postData());
            $this->redirect(View::url('adminMatch', 'index'));
        }
        $nationModel = new NationModel();
        $groupModel = new GroupModel();
        $this->render('admin/match/form', [
            'title' => '添加比赛', 'nations' => $nationModel->findAll('1=1', [], 'name_cn ASC'),
            'groups' => $groupModel->getAll(), 'match' => null,
        ], 'layouts/admin');
    }

    /** 编辑比赛（更新比分） */
    public function edit($id = 0)
    {
        $this->auth();
        $matchModel = new MatchModel();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $matchModel->update($this->postData(), 'id = ?', [(int)$id]);
            $this->redirect(View::url('adminMatch', 'index'));
        }
        $nationModel = new NationModel();
        $groupModel = new GroupModel();
        $match = $matchModel->findById((int)$id);
        $this->render('admin/match/form', [
            'title' => '编辑比赛', 'nations' => $nationModel->findAll('1=1', [], 'name_cn ASC'),
            'groups' => $groupModel->getAll(), 'match' => $match,
        ], 'layouts/admin');
    }

    /** 删除比赛 */
    public function delete($id = 0)
    {
        $this->auth();
        $matchModel = new MatchModel();
        $matchModel->delete('id = ?', [(int)$id]);
        $this->redirect(View::url('adminMatch', 'index'));
    }

    /** 收集表单数据 */
    private function postData()
    {
        return [
            'group_id'       => (int)($_POST['group_id'] ?? 0) ?: null,
            'stage'          => trim($_POST['stage'] ?? '小组赛'),
            'home_nation_id' => (int)($_POST['home_nation_id'] ?? 0),
            'away_nation_id' => (int)($_POST['away_nation_id'] ?? 0),
            'home_score'     => (int)($_POST['home_score'] ?? 0),
            'away_score'     => (int)($_POST['away_score'] ?? 0),
            'match_time'     => trim($_POST['match_time'] ?? '') ?: null,
            'venue'          => trim($_POST['venue'] ?? ''),
            'status'         => (int)($_POST['status'] ?? 2),
            'created_at'     => date('Y-m-d H:i:s'),
        ];
    }
}
