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
        return $this->query("SELECT * FROM `member` WHERE team_id = ? ORDER BY order_no ASC, id ASC", [$teamId]);
    }
}
