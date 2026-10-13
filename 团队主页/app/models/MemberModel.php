<?php
/**
 * 文件名: MemberModel.php
 * 功能  : 团队成员表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class MemberModel extends Model
{
    protected $table = 'member';

    /** 查询某团队的成员（按排序） */
    public function getByTeam($teamId = 1)
    {
        $rows = $this->query("SELECT * FROM `member` WHERE team_id = ? ORDER BY order_no ASC, id ASC", [$teamId]);
        if ((int)$teamId !== 1) { return $rows; }
        $hasYangProfile = false;
        $hasXichunProfile = false;
        foreach ($rows as &$row) {
            if ((int)$row['id'] === 4 || $row['name'] === '队员丙（占位）') {
                $row = array_merge($row, YangProfile::data($row['id']));
                $hasYangProfile = true;
            }
            if ($row['student_id'] === '2410721' || $row['name'] === '何熹淳') {
                $row = array_merge($row, XichunProfile::data($row['id']));
                $hasXichunProfile = true;
            }
        }
        unset($row);
        if (!$hasYangProfile) { $rows[] = YangProfile::data(); }
        if (!$hasXichunProfile) { $rows[] = XichunProfile::data(); }
        return $rows;
    }

    public function findById($id)
    {
        if ((int)$id === 4) {
            $row = parent::findById($id);
            return $row ? array_merge($row, YangProfile::data($row['id'])) : YangProfile::data();
        }
        if ((int)$id === 2410721) { return XichunProfile::data(); }
        $row = parent::findById($id);
        if ($row && ($row['student_id'] === '2410721' || $row['name'] === '何熹淳')) {
            return array_merge($row, XichunProfile::data($row['id']));
        }
        return $row;
    }
}
