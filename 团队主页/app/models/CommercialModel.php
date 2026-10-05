<?php
/**
 * 文件名: CommercialModel.php
 * 功能  : 球员商业价值表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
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
