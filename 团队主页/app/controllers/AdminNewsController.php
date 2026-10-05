<?php
/**
 * 文件名: AdminNewsController.php
 * 功能  : 后台资讯管理（发布/编辑/删除）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class AdminNewsController extends AdminController
{
    /** 资讯列表 */
    public function index()
    {
        $this->auth();
        $page = max(1, (int)($_GET['page'] ?? 1));
        $newsModel = new NewsModel();
        $news = $newsModel->getAllWithAuthor($page, 10, $total);
        $this->render('admin/news/index', ['title' => '资讯管理', 'news' => $news, 'page' => $page, 'total' => $total], 'layouts/admin');
    }

    /** 新增资讯 */
    public function add()
    {
        $this->auth();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $newsModel = new NewsModel();
            $newsModel->insert($this->postData());
            $this->redirect(View::url('adminNews', 'index'));
        }
        $this->render('admin/news/form', ['title' => '发布资讯', 'news' => null], 'layouts/admin');
    }

    /** 编辑资讯 */
    public function edit($id = 0)
    {
        $this->auth();
        $newsModel = new NewsModel();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $newsModel->update($this->postData(), 'id = ?', [(int)$id]);
            $this->redirect(View::url('adminNews', 'index'));
        }
        $news = $newsModel->findById((int)$id);
        $this->render('admin/news/form', ['title' => '编辑资讯', 'news' => $news], 'layouts/admin');
    }

    /** 删除资讯 */
    public function delete($id = 0)
    {
        $this->auth();
        $newsModel = new NewsModel();
        $newsModel->delete('id = ?', [(int)$id]);
        $this->redirect(View::url('adminNews', 'index'));
    }

    /** 收集表单数据 */
    private function postData()
    {
        return [
            'title'        => trim($_POST['title'] ?? ''),
            'content'      => trim($_POST['content'] ?? ''),
            'category'     => trim($_POST['category'] ?? '赛事'),
            'author_id'    => (int)($_SESSION['admin_id'] ?? 1),
            'cover'        => trim($_POST['cover'] ?? ''),
            'publish_time' => trim($_POST['publish_time'] ?? '') ?: date('Y-m-d H:i:s'),
            'status'       => (int)($_POST['status'] ?? 1),
            'created_at'   => date('Y-m-d H:i:s'),
        ];
    }
}
