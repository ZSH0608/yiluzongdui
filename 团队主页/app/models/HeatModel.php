<?php
/**
 * 文件名: HeatModel.php
 * 功能  : 讨论度记录表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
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
