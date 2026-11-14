<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）、何熹淳（2410721）
 * This is the admin controller for guestbook moderation.
 */

class AdminMessageController extends AdminController
{
    /** 留言列表（按状态筛选） */
    public function index()
    {
        $this->auth();
        $status = (int)($_GET['status'] ?? 0);
        $status = in_array($status, [0, 1, 2], true) ? $status : 0;
        $page = max(1, (int)($_GET['page'] ?? 1));
        $messageModel = new MessageModel();
        $messages = $messageModel->getByStatus($status, $page, 10, $total);
        $this->render('admin/message/index', [
            'title' => '留言审核', 'messages' => $messages,
            'status' => $status, 'page' => $page, 'total' => $total,
        ], 'layouts/admin');
    }

    /** 审核通过 */
    public function approve($id = 0)
    {
        $this->auth();
        $messageModel = new MessageModel();
        $messageModel->update(['status' => 1], 'id = ?', [(int)$id]);
        $this->redirect(View::url('adminMessage', 'index') . '&status=0');
    }

    /** 驳回 */
    public function reject($id = 0)
    {
        $this->auth();
        $messageModel = new MessageModel();
        $messageModel->update(['status' => 2], 'id = ?', [(int)$id]);
        $this->redirect(View::url('adminMessage', 'index') . '&status=0');
    }

    /** 回复留言 */
    public function reply($id = 0)
    {
        $this->auth();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $reply = trim($_POST['reply'] ?? '');
            if ($reply !== '') {
                $messageModel = new MessageModel();
                $messageModel->update(['reply' => $reply], 'id = ?', [(int)$id]);
            }
        }
        $this->redirect(View::url('adminMessage', 'index') . '&status=1');
    }

    /** 删除留言 */
    public function delete($id = 0)
    {
        $this->auth();
        $messageModel = new MessageModel();
        $messageModel->delete('id = ?', [(int)$id]);
        $this->redirect(View::url('adminMessage', 'index'));
    }
}
