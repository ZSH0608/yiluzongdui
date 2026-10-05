<?php
/**
 * 文件名: AdminController.php
 * 功能  : 后台控制器基类（登录/退出/仪表盘 + 鉴权）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class AdminController extends Controller
{
    /** 登录鉴权：未登录跳转登录页 */
    protected function auth()
    {
        if (empty($_SESSION['admin_id'])) {
            $this->redirect(View::url('admin', 'login'));
        }
    }

    /** 登录页 */
    public function login()
    {
        if (!empty($_SESSION['admin_id'])) {
            $this->redirect(View::url('admin', 'index'));
        }
        $error = '';
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $username = trim($_POST['username'] ?? '');
            $password = $_POST['password'] ?? '';
            $adminModel = new AdminModel();
            $admin = $adminModel->findByUsername($username);
            if ($admin && $admin['status'] == 1 && password_verify($password, $admin['password'])) {
                $_SESSION['admin_id'] = $admin['id'];
                $_SESSION['admin_name'] = $admin['real_name'] ?: $admin['username'];
                $adminModel->update(['last_login' => date('Y-m-d H:i:s')], 'id = ?', [$admin['id']]);
                $this->redirect(View::url('admin', 'index'));
            }
            $error = '用户名或密码错误';
        }
        $this->render('admin/login', ['title' => '后台登录', 'error' => $error], 'layouts/admin_login');
    }

    /** 退出登录 */
    public function logout()
    {
        unset($_SESSION['admin_id'], $_SESSION['admin_name']);
        $this->redirect(View::url('admin', 'login'));
    }

    /** 后台首页（仪表盘） */
    public function index()
    {
        $this->auth();
        $nationModel   = new NationModel();
        $playerModel   = new PlayerModel();
        $matchModel    = new MatchModel();
        $goalModel     = new GoalModel();
        $messageModel  = new MessageModel();
        $newsModel     = new NewsModel();
        $stats = [
            'nations'          => $nationModel->count(),
            'players'          => $playerModel->count(),
            'matches'          => $matchModel->count(),
            'goals'            => $goalModel->count(),
            'pending_messages' => $messageModel->count('status = 0'),
            'news'             => $newsModel->count(),
        ];
        $this->render('admin/dashboard', [
            'title' => '后台首页',
            'stats' => $stats,
        ], 'layouts/admin');
    }
}
