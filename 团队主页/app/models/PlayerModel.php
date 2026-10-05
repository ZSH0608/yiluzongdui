<?php
/**
 * 文件名: PlayerModel.php
 * 功能  : 球员表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class PlayerModel extends Model
{
    protected $table = 'player';

    /** 球员列表（带球队中文名） */
    public function getAllWithNation($page = 1, $pageSize = 20, &$total = 0)
    {
        $total = (int)$this->queryOne("SELECT COUNT(*) AS c FROM `player`")['c'];
        $offset = ($page - 1) * $pageSize;
        return $this->query(
            "SELECT p.*, n.name_cn AS nation_name FROM `player` p LEFT JOIN `nation` n ON n.id = p.nation_id ORDER BY p.market_value DESC LIMIT {$pageSize} OFFSET {$offset}"
        );
    }

    /** 按球队查询球员 */
    public function getByNation($nationId)
    {
        return $this->query("SELECT * FROM `player` WHERE nation_id = ? ORDER BY market_value DESC", [$nationId]);
    }

    /** 各队阵容总身价（用于雷达图） */
    public function getNationMarketSums()
    {
        return $this->query("SELECT nation_id, ROUND(SUM(market_value),0) AS total FROM `player` GROUP BY nation_id");
    }

    /** 身价 TOP 榜 */
    public function getTopMarketValue($limit = 20)
    {
        return $this->query(
            "SELECT p.*, n.name_cn AS nation_name FROM `player` p LEFT JOIN `nation` n ON n.id = p.nation_id ORDER BY p.market_value DESC LIMIT {$limit}"
        );
    }
}
