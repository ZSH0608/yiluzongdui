<?php
/**
 * 文件名: ResourceModel.php
 * 功能  : 作业下载资源表模型
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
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
