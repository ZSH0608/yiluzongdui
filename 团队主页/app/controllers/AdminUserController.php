<?php
/**
 * 文件名: AdminUserController.php
 * 功能  : 后台管理员账号管理（增删改查）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class AdminUserController extends AdminController
{
    /** 管理员列表 */
    public function index()
    {
        $this->auth();
        $adminModel = new AdminModel();
        $admins = $adminModel->findAll('1=1', [], 'id ASC');
        $this->render('admin/user/index', ['title' => '管理员管理', 'admins' => $admins], 'layouts/admin');
    }

    /** 新增管理员 */
    public function add()
    {
        $this->auth();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $adminModel = new AdminModel();
            $adminModel->insert($this->postData());
            $this->redirect(View::url('adminUser', 'index'));
        }
        $this->render('admin/user/form', ['title' => '添加管理员', 'admin' => null], 'layouts/admin');
    }

    /** 编辑管理员 */
    public function edit($id = 0)
    {
        $this->auth();
        $adminModel = new AdminModel();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $adminModel->update($this->postData(), 'id = ?', [(int)$id]);
            $this->redirect(View::url('adminUser', 'index'));
        }
        $admin = $adminModel->findById((int)$id);
        $this->render('admin/user/form', ['title' => '编辑管理员', 'admin' => $admin], 'layouts/admin');
    }

    /** 删除管理员 */
    public function delete($id = 0)
    {
        $this->auth();
        if ((int)$id === (int)($_SESSION['admin_id'] ?? 0)) {
            $this->redirect(View::url('adminUser', 'index')); // 不允许删除自己
        }
        $adminModel = new AdminModel();
        $adminModel->delete('id = ?', [(int)$id]);
        $this->redirect(View::url('adminUser', 'index'));
    }

    /** 收集表单数据（密码为空则不修改） */
    private function postData()
    {
        $data = [
            'username'   => trim($_POST['username'] ?? ''),
            'real_name'  => trim($_POST['real_name'] ?? ''),
            'role'       => (int)($_POST['role'] ?? 2),
            'status'     => (int)($_POST['status'] ?? 1),
            'created_at' => date('Y-m-d H:i:s'),
        ];
        $password = trim($_POST['password'] ?? '');
        if ($password !== '') {
            $data['password'] = password_hash($password, PASSWORD_DEFAULT);
        }
        return $data;
    }
}
