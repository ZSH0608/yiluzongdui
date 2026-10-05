<?php
/**
 * 文件名: GroupModel.php
 * 功能  : 小组表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class GroupModel extends Model
{
    protected $table = 'match_group';

    /** 全部小组（A~L） */
    public function getAll()
    {
        return $this->query("SELECT * FROM `match_group` ORDER BY group_name ASC");
    }
}
