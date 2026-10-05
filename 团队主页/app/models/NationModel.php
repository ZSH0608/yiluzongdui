<?php
/**
 * 文件名: NationModel.php
 * 功能  : 参赛球队表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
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
