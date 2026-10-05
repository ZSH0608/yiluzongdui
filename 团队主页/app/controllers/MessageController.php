<?php
/**
 * 文件名: MessageController.php
 * 功能  : 留言板控制器（查看已审核留言 + 提交留言）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class MessageController extends Controller
{
    /** 留言板（仅显示审核通过的留言） */
    public function index()
    {
        $page = max(1, (int)($_GET['page'] ?? 1));
        $messageModel = new MessageModel();
        $messages = $messageModel->getApproved($page, 10, $total);
        $this->render('front/message/index', [
            'title'    => '留言板',
            'messages' => $messages,
            'page'     => $page,
            'total'    => $total,
            'submitted' => isset($_GET['submitted']),
        ]);
    }

    /** 提交留言（提交后待审核） */
    public function submit()
    {
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $nickname = trim($_POST['nickname'] ?? '');
            $email    = trim($_POST['email'] ?? '');
            $content  = trim($_POST['content'] ?? '');
            if ($content !== '') {
                $messageModel = new MessageModel();
                $messageModel->insert([
                    'nickname'   => $nickname !== '' ? $nickname : '匿名',
                    'email'      => $email,
                    'content'    => $content,
                    'status'     => 0, // 待审核
                    'created_at' => date('Y-m-d H:i:s'),
                ]);
            }
        }
        $this->redirect(View::url('message', 'index') . '&submitted=1');
    }
}
