<?php
/**
 * 文件名: AdminModel.php
 * 功能  : 管理员表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class AdminModel extends Model
{
    protected $table = 'admin';

    /** 按用户名查询管理员 */
    public function findByUsername($username)
    {
        return $this->queryOne("SELECT * FROM `admin` WHERE username = ?", [$username]);
    }
}
