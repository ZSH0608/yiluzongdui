<?php
/**
 * 文件名: MemberModel.php
 * 功能  : 团队成员表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.1
 * 说明  : Profile 仅补全空字段；后台已保存的邮箱/简介等以数据库为准
 */
class MemberModel extends Model
{
    protected $table = 'member';

    /**
     * 合并个人资料覆盖：数据库已有非空值优先（保证后台编辑可生效），
     * 仅当库中为空时再用 Profile 默认值（头像、简介等）。
     */
    private function applyProfile(array $row, array $profile)
    {
        $merged = array_merge($profile, $row);
        foreach ($profile as $key => $value) {
            if ($value === '' || $value === null) {
                continue;
            }
            $current = $merged[$key] ?? null;
            if ($current === '' || $current === null) {
                $merged[$key] = $value;
            }
        }
        return $merged;
    }

    private function isZhang(array $row)
    {
        return (int)$row['id'] === 1
            || ($row['student_id'] ?? '') === '2413157'
            || ($row['name'] ?? '') === '张书晗';
    }

    private function isYang(array $row)
    {
        return ($row['name'] ?? '') === '队员丙（占位）'
            || ($row['name'] ?? '') === '阳雨洁'
            || ($row['student_id'] ?? '') === '2412806';
    }

    private function isXichun(array $row)
    {
        return ($row['student_id'] ?? '') === '2410721'
            || ($row['name'] ?? '') === '何熹淳';
    }

    /** 查询某团队的成员（按排序） */
    public function getByTeam($teamId = 1)
    {
        $rows = $this->query("SELECT * FROM `member` WHERE team_id = ? ORDER BY order_no ASC, id ASC", [$teamId]);
        if ((int)$teamId !== 1) {
            return $rows;
        }
        $hasZhangProfile = false;
        $hasYangProfile = false;
        $hasXichunProfile = false;
        foreach ($rows as &$row) {
            if ($this->isZhang($row)) {
                $row = $this->applyProfile($row, ZhangProfile::data($row['id']));
                $hasZhangProfile = true;
            }
            if ($this->isYang($row)) {
                $row = $this->applyProfile($row, YangProfile::data($row['id']));
                $hasYangProfile = true;
            }
            if ($this->isXichun($row)) {
                $row = $this->applyProfile($row, XichunProfile::data($row['id']));
                $hasXichunProfile = true;
            }
        }
        unset($row);
        if (!$hasZhangProfile) {
            array_unshift($rows, ZhangProfile::data());
        }
        if (!$hasYangProfile) {
            $rows[] = YangProfile::data();
        }
        if (!$hasXichunProfile) {
            $rows[] = XichunProfile::data();
        }
        return $rows;
    }

    public function findById($id)
    {
        $id = (int)$id;
        if ($id === 2413157) {
            $id = 1;
        }
        if ($id === 2410721) {
            $row = parent::findById(2);
            if ($row && $this->isXichun($row)) {
                return $this->applyProfile($row, XichunProfile::data($row['id']));
            }
            return XichunProfile::data();
        }

        $row = parent::findById($id);
        if (!$row) {
            if ($id === 1) {
                return ZhangProfile::data();
            }
            if ($id === 4) {
                return YangProfile::data();
            }
            return null;
        }

        if ($this->isZhang($row)) {
            return $this->applyProfile($row, ZhangProfile::data($row['id']));
        }
        if ($this->isYang($row)) {
            return $this->applyProfile($row, YangProfile::data($row['id']));
        }
        if ($this->isXichun($row)) {
            return $this->applyProfile($row, XichunProfile::data($row['id']));
        }
        return $row;
    }
}
