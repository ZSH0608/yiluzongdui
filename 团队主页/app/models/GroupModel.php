<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the match group model for World Cup groups.
 */

class GroupModel extends Model
{
    protected $table = 'match_group';

    /** 全部小组（A~L） */
    public function getAll()
    {
        return $this->query("SELECT * FROM `match_group` ORDER BY group_name ASC");
    }
}
