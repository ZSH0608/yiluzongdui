<?php
/**
 * Team: 一路纵队
 * Coding by 张哲宇（2412101）
 * This is the goal model that builds the top scorers ranking.
 */

class GoalModel extends Model
{
    protected $table = 'goal';

    /** 射手榜 TOP N（按进球数排序） */
    public function getTopScorers($limit = 10)
    {
        return $this->query(
            "SELECT p.id AS player_id, p.name AS player_name, p.position, n.name_cn AS nation_name, n.id AS nation_id, n.flag AS nation_flag,
                    COUNT(*) AS goals
             FROM `goal` g
             JOIN `player` p ON p.id = g.player_id
             JOIN `nation` n ON n.id = g.nation_id
             WHERE g.goal_type != '乌龙'
             GROUP BY g.player_id, p.name, p.position, n.name_cn, n.id
             ORDER BY goals DESC, p.name ASC
             LIMIT {$limit}"
        );
    }

    /** 总进球数 */
    public function getTotalGoals()
    {
        $row = $this->queryOne("SELECT COUNT(*) AS c FROM `goal`");
        return (int)$row['c'];
    }
}
