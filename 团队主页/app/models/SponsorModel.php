<?php
/**
 * 文件名: SponsorModel.php
 * 功能  : 赞助商表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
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
