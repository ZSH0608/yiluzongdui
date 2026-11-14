<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the match model for schedules and knockout data.
 */

class MatchModel extends Model
{
    protected $table = 'match';

    /** 比赛列表（带主客队中文名） */
    public function getAllWithNames($where = '1=1', $params = [], $order = 'match_time ASC')
    {
        return $this->query(
            "SELECT m.*, h.name_cn AS home_name, h.flag AS home_flag, a.name_cn AS away_name, a.flag AS away_flag
             FROM `match` m
             LEFT JOIN `nation` h ON h.id = m.home_nation_id
             LEFT JOIN `nation` a ON a.id = m.away_nation_id
             WHERE {$where} ORDER BY {$order}", $params
        );
    }

    /** 按阶段查询比赛 */
    public function getByStage($stage)
    {
        return $this->getAllWithNames('m.stage = ?', [$stage]);
    }

    /** 某小组的小组赛 */
    public function getGroupMatches($groupId)
    {
        return $this->getAllWithNames('m.group_id = ?', [$groupId]);
    }

    /** 淘汰赛（32强~决赛） */
    public function getKnockout()
    {
        return $this->getAllWithNames("m.stage != '小组赛'", [], 'm.id ASC');
    }
}
