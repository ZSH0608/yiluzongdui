<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the player commercial value model for the dashboard market chart.
 */

class CommercialModel extends Model
{
    protected $table = 'player_commercial';

    /** 商业价值 TOP（带球员与球队信息） */
    public function getTop($limit = 20)
    {
        return $this->query(
            "SELECT pc.*, p.name AS player_name, n.name_cn AS nation_name
             FROM `player_commercial` pc
             JOIN `player` p ON p.id = pc.player_id
             JOIN `nation` n ON n.id = p.nation_id
             ORDER BY pc.off_field_income DESC LIMIT {$limit}"
        );
    }
}
