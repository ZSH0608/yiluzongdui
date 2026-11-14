<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is a placeholder model for sponsor (chart not delivered).
 */

class SponsorModel extends Model
{
    protected $table = 'sponsor';

    /** 按级别查询赞助商 */
    public function getByTier($tier)
    {
        return $this->query("SELECT * FROM `sponsor` WHERE tier = ? ORDER BY id ASC", [$tier]);
    }

    /** 全量统计：按行业分布 */
    public function getIndustryStats()
    {
        return $this->query("SELECT industry, COUNT(*) AS cnt FROM `sponsor` GROUP BY industry ORDER BY cnt DESC");
    }
}
