<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the admin account model used by backend login.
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
