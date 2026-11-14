<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the news model for published articles and view counts.
 */

class NewsModel extends Model
{
    protected $table = 'news';

    /** 已发布资讯列表（分页） */
    public function getPublished($page = 1, $pageSize = 10, &$total = 0, $category = '')
    {
        $where = 'n.status = 1';
        $params = [];
        if ($category) {
            $where .= ' AND n.category = ?';
            $params[] = $category;
        }
        $total = (int)$this->queryOne("SELECT COUNT(*) AS c FROM `news` n WHERE {$where}", $params)['c'];
        $offset = ($page - 1) * $pageSize;
        return $this->query(
            "SELECT n.*, a.real_name AS author_name FROM `news` n LEFT JOIN `admin` a ON a.id = n.author_id
             WHERE {$where} ORDER BY n.publish_time DESC LIMIT {$pageSize} OFFSET {$offset}", $params
        );
    }

    /** 浏览量 +1 */
    public function incrementView($id)
    {
        return $this->execute("UPDATE `news` SET view_count = view_count + 1 WHERE id = ?", [$id]);
    }

    /** 全部资讯（后台管理用，含草稿） */
    public function getAllWithAuthor($page = 1, $pageSize = 10, &$total = 0)
    {
        $total = (int)$this->queryOne("SELECT COUNT(*) AS c FROM `news`")['c'];
        $offset = ($page - 1) * $pageSize;
        return $this->query(
            "SELECT n.*, a.real_name AS author_name FROM `news` n LEFT JOIN `admin` a ON a.id = n.author_id
             ORDER BY n.id DESC LIMIT {$pageSize} OFFSET {$offset}"
        );
    }
}
