<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is a placeholder model for betting_odds (chart not delivered).
 */

class OddsModel extends Model
{
    protected $table = 'betting_odds';

    /** 某比赛的赔率快照 */
    public function getByMatch($matchId)
    {
        return $this->query("SELECT * FROM `betting_odds` WHERE match_id = ? ORDER BY snapshot_time DESC", [$matchId]);
    }
}
