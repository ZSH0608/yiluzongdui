<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the resource model for registered downloadable files.
 */

class ResourceModel extends Model
{
    protected $table = 'resource';

    /** 按类型查询资源 */
    public function getByType($type)
    {
        return $this->query("SELECT * FROM `resource` WHERE type = ? ORDER BY id ASC", [$type]);
    }
}
