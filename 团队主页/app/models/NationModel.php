<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the nation (team) model for group listings and details.
 */

class NationModel extends Model
{
    protected $table = 'nation';

    /** 球队列表（带小组名） */
    public function getAllWithGroup()
    {
        return $this->query(
            "SELECT n.*, g.group_name FROM `nation` n LEFT JOIN `match_group` g ON g.id = n.group_id ORDER BY g.group_name ASC, n.fifa_rank ASC"
        );
    }

    /** 按小组查询球队 */
    public function getByGroup($groupId)
    {
        return $this->query("SELECT * FROM `nation` WHERE group_id = ? ORDER BY fifa_rank ASC", [$groupId]);
    }
}
