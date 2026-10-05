<?php
/**
 * 文件名: StandingModel.php
 * 功能  : 积分榜表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class StandingModel extends Model
{
    protected $table = 'standing';

    /** 某小组积分榜（按积分、净胜球、进球排序） */
    public function getGroupStanding($groupId)
    {
        return $this->query(
            "SELECT s.*, n.name_cn, n.name_en, n.flag
             FROM `standing` s JOIN `nation` n ON n.id = s.nation_id
             WHERE s.group_id = ? ORDER BY s.points DESC, s.goal_diff DESC, s.goals_for DESC", [$groupId]
        );
    }

    /** 全组积分榜 */
    public function getAllWithNation()
    {
        return $this->query(
            "SELECT s.*, n.name_cn, n.name_en, g.group_name
             FROM `standing` s
             JOIN `nation` n ON n.id = s.nation_id
             JOIN `match_group` g ON g.id = s.group_id
             ORDER BY g.group_name ASC, s.points DESC, s.goal_diff DESC"
        );
    }
}
