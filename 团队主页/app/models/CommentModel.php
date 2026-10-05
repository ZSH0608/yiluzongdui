<?php
/**
 * 文件名: CommentModel.php
 * 功能  : 评论表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class CommentModel extends Model
{
    protected $table = 'comment';

    /** 某资讯的评论 */
    public function getByNews($newsId)
    {
        return $this->query("SELECT * FROM `comment` WHERE news_id = ? ORDER BY id ASC", [$newsId]);
    }
}
