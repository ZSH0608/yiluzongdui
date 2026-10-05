<?php
/**
 * 文件名: AdminResourceController.php
 * 功能  : 后台资源管理（作业文件增删）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class AdminResourceController extends AdminController
{
    /** 资源列表 */
    public function index()
    {
        $this->auth();
        $resourceModel = new ResourceModel();
        $resources = $resourceModel->findAll('1=1', [], 'id ASC');
        $this->render('admin/resource/index', ['title' => '资源管理', 'resources' => $resources], 'layouts/admin');
    }

    /** 新增资源 */
    public function add()
    {
        $this->auth();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $resourceModel = new ResourceModel();
            $resourceModel->insert([
                'title'       => trim($_POST['title'] ?? ''),
                'type'        => (int)($_POST['type'] ?? 1),
                'owner'       => trim($_POST['owner'] ?? ''),
                'file_path'   => trim($_POST['file_path'] ?? ''),
                'upload_time' => date('Y-m-d H:i:s'),
                'created_at'  => date('Y-m-d H:i:s'),
            ]);
            $this->redirect(View::url('adminResource', 'index'));
        }
        $this->render('admin/resource/form', ['title' => '添加资源', 'resource' => null], 'layouts/admin');
    }

    /** 编辑资源 */
    public function edit($id = 0)
    {
        $this->auth();
        $resourceModel = new ResourceModel();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $resourceModel->update([
                'title'     => trim($_POST['title'] ?? ''),
                'type'      => (int)($_POST['type'] ?? 1),
                'owner'     => trim($_POST['owner'] ?? ''),
                'file_path' => trim($_POST['file_path'] ?? ''),
            ], 'id = ?', [(int)$id]);
            $this->redirect(View::url('adminResource', 'index'));
        }
        $resource = $resourceModel->findById((int)$id);
        $this->render('admin/resource/form', ['title' => '编辑资源', 'resource' => $resource], 'layouts/admin');
    }

    /** 删除资源 */
    public function delete($id = 0)
    {
        $this->auth();
        $resourceModel = new ResourceModel();
        $resourceModel->delete('id = ?', [(int)$id]);
        $this->redirect(View::url('adminResource', 'index'));
    }
}
