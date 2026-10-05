<?php
/**
 * 文件名: OddsModel.php
 * 功能  : 竞彩赔率快照表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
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
