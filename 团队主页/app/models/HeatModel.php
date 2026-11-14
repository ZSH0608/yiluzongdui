<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is a placeholder model for heat_record (chart not delivered).
 */

class HeatModel extends Model
{
    protected $table = 'heat_record';

    /** 某球员的热度时间序列 */
    public function getByPlayer($playerId)
    {
        return $this->query("SELECT * FROM `heat_record` WHERE player_id = ? ORDER BY stat_date ASC", [$playerId]);
    }
}
