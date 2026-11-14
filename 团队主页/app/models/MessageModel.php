<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）、何熹淳（2410721）
 * This is the guestbook message model for approved and moderated messages.
 */

class MessageModel extends Model
{
    protected $table = 'message';

    /** 已审核通过的留言（前台展示，分页） */
    public function getApproved($page = 1, $pageSize = 10, &$total = 0)
    {
        $total = (int)$this->queryOne("SELECT COUNT(*) AS c FROM `message` WHERE status = 1")['c'];
        $offset = ($page - 1) * $pageSize;
        return $this->query("SELECT * FROM `message` WHERE status = 1 ORDER BY id DESC LIMIT {$pageSize} OFFSET {$offset}");
    }

    /** 按状态查询留言（后台管理） */
    public function getByStatus($status, $page = 1, $pageSize = 10, &$total = 0)
    {
        $total = (int)$this->queryOne("SELECT COUNT(*) AS c FROM `message` WHERE status = ?", [$status])['c'];
        $offset = ($page - 1) * $pageSize;
        return $this->query("SELECT * FROM `message` WHERE status = ? ORDER BY id DESC LIMIT {$pageSize} OFFSET {$offset}", [$status]);
    }
}
