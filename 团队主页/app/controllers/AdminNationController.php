<?php
/**
 * 文件名: AdminNationController.php
 * 功能  : 后台球队管理（增删改查）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class AdminNationController extends AdminController
{
    /** 球队列表 */
    public function index()
    {
        $this->auth();
        $nationModel = new NationModel();
        $nations = $nationModel->getAllWithGroup();
        $this->render('admin/nation/index', ['title' => '球队管理', 'nations' => $nations], 'layouts/admin');
    }

    /** 新增球队 */
    public function add()
    {
        $this->auth();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $nationModel = new NationModel();
            $nationModel->insert($this->postData());
            $this->redirect(View::url('adminNation', 'index'));
        }
        $groupModel = new GroupModel();
        $this->render('admin/nation/form', ['title' => '添加球队', 'groups' => $groupModel->getAll(), 'nation' => null], 'layouts/admin');
    }

    /** 编辑球队 */
    public function edit($id = 0)
    {
        $this->auth();
        $nationModel = new NationModel();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $nationModel->update($this->postData(), 'id = ?', [(int)$id]);
            $this->redirect(View::url('adminNation', 'index'));
        }
        $groupModel = new GroupModel();
        $nation = $nationModel->findById((int)$id);
        $this->render('admin/nation/form', ['title' => '编辑球队', 'groups' => $groupModel->getAll(), 'nation' => $nation], 'layouts/admin');
    }

    /** 删除球队 */
    public function delete($id = 0)
    {
        $this->auth();
        $nationModel = new NationModel();
        $nationModel->delete('id = ?', [(int)$id]);
        $this->redirect(View::url('adminNation', 'index'));
    }

    /** 收集表单数据 */
    private function postData()
    {
        return [
            'name_cn'       => trim($_POST['name_cn'] ?? ''),
            'name_en'       => trim($_POST['name_en'] ?? ''),
            'group_id'      => (int)($_POST['group_id'] ?? 0) ?: null,
            'confederation' => trim($_POST['confederation'] ?? ''),
            'fifa_rank'     => (int)($_POST['fifa_rank'] ?? 0) ?: null,
            'coach'         => trim($_POST['coach'] ?? ''),
            'created_at'    => date('Y-m-d H:i:s'),
        ];
    }
}
