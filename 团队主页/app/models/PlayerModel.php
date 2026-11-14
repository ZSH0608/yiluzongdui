<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）、张书晗（2413157）
 * This is the player model for lists, squads, search and market-value queries.
 */

class PlayerModel extends Model
{
    protected $table = 'player';

    /** 球员列表（带球队中文名；可按球员名/球队名筛选，支持中文译名） */
    public function getAllWithNation($page = 1, $pageSize = 20, &$total = 0, $keyword = '')
    {
        $page = max(1, (int)$page);
        $pageSize = max(1, (int)$pageSize);
        $keyword = trim((string)$keyword);

        if ($keyword === '') {
            $total = (int)$this->queryOne("SELECT COUNT(*) AS c FROM `player`")['c'];
            $offset = ($page - 1) * $pageSize;
            return $this->query(
                "SELECT p.*, n.name_cn AS nation_name FROM `player` p LEFT JOIN `nation` n ON n.id = p.nation_id ORDER BY p.market_value DESC LIMIT {$pageSize} OFFSET {$offset}"
            );
        }

        $like = '%' . $keyword . '%';
        $rows = $this->query(
            "SELECT p.*, n.name_cn AS nation_name
             FROM `player` p
             LEFT JOIN `nation` n ON n.id = p.nation_id
             WHERE p.name LIKE ? OR IFNULL(n.name_cn,'') LIKE ? OR IFNULL(n.name_en,'') LIKE ? OR IFNULL(p.club,'') LIKE ?
             ORDER BY p.market_value DESC",
            [$like, $like, $like, $like]
        );

        // 中文关键词：补充译名命中的球员（数据库存英文名）
        if (preg_match('/[\x{4e00}-\x{9fff}]/u', $keyword)) {
            $hitIds = array_fill_keys(array_column($rows, 'id'), true);
            $all = $this->query(
                "SELECT p.*, n.name_cn AS nation_name FROM `player` p LEFT JOIN `nation` n ON n.id = p.nation_id ORDER BY p.market_value DESC"
            );
            foreach ($all as $r) {
                if (isset($hitIds[$r['id']])) {
                    continue;
                }
                $nameCn = Translate::player($r['name']);
                $clubCn = Translate::club($r['club'] ?? '');
                if (
                    mb_strpos($nameCn, $keyword) !== false
                    || mb_strpos((string)($r['nation_name'] ?? ''), $keyword) !== false
                    || mb_strpos($clubCn, $keyword) !== false
                ) {
                    $rows[] = $r;
                    $hitIds[$r['id']] = true;
                }
            }
            usort($rows, function ($a, $b) {
                return ((float)$b['market_value'] <=> (float)$a['market_value']);
            });
        }

        $total = count($rows);
        return array_slice($rows, ($page - 1) * $pageSize, $pageSize);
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

    /** 身价 TOP 榜（倒序：身价从高到低） */
    public function getTopMarketValue($limit = 20)
    {
        $limit = max(1, (int)$limit);
        return $this->query(
            "SELECT p.*, n.name_cn AS nation_name FROM `player` p LEFT JOIN `nation` n ON n.id = p.nation_id ORDER BY p.market_value DESC LIMIT {$limit}"
        );
    }

    /** 按 ID 列表取球员（保持身价倒序） */
    public function getByIdsOrdered(array $ids)
    {
        $ids = array_values(array_unique(array_filter(array_map('intval', $ids))));
        if (!$ids) {
            return [];
        }
        $placeholders = implode(',', array_fill(0, count($ids), '?'));
        return $this->query(
            "SELECT p.*, n.name_cn AS nation_name FROM `player` p LEFT JOIN `nation` n ON n.id = p.nation_id WHERE p.id IN ({$placeholders}) ORDER BY p.market_value DESC",
            $ids
        );
    }

    /**
     * 身价榜选择面板检索：英文名 / 球队中文名 / 译名反查
     */
    public function searchForPicker($keyword = '', $limit = 80)
    {
        $limit = max(1, min(120, (int)$limit));
        $keyword = trim((string)$keyword);
        if ($keyword === '') {
            return $this->getTopMarketValue($limit);
        }

        $like = '%' . $keyword . '%';
        $rows = $this->query(
            "SELECT p.*, n.name_cn AS nation_name
             FROM `player` p
             LEFT JOIN `nation` n ON n.id = p.nation_id
             WHERE p.name LIKE ? OR IFNULL(n.name_cn,'') LIKE ? OR IFNULL(n.name_en,'') LIKE ?
             ORDER BY p.market_value DESC
             LIMIT {$limit}",
            [$like, $like, $like]
        );

        $enNames = Translate::matchingEnglishNames($keyword);
        if ($enNames) {
            $enNames = array_slice($enNames, 0, 80);
            $placeholders = implode(',', array_fill(0, count($enNames), '?'));
            $extra = $this->query(
                "SELECT p.*, n.name_cn AS nation_name
                 FROM `player` p
                 LEFT JOIN `nation` n ON n.id = p.nation_id
                 WHERE p.name IN ({$placeholders})
                 ORDER BY p.market_value DESC",
                $enNames
            );
            $seen = array_fill_keys(array_column($rows, 'id'), true);
            foreach ($extra as $row) {
                if (!isset($seen[$row['id']])) {
                    $rows[] = $row;
                    $seen[$row['id']] = true;
                }
            }
            usort($rows, function ($a, $b) {
                return ((float)$b['market_value'] <=> (float)$a['market_value']);
            });
        }

        return array_slice($rows, 0, $limit);
    }
}
