<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the news comment model.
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
