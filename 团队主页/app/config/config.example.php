<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the example config template for database and app settings.
 */

return [
    // 站点信息
    'site_name' => '一路纵队',           // 团队名称 / 站点标题
    'site_desc' => '一路纵队团队主页',    // 站点描述
    'site_theme' => '世界杯主题',         // 站点主题

    // 数据库连接配置（请与实际环境保持一致）
    'db' => [
        'host'     => '127.0.0.1',
        'port'     => 3306,
        'username' => 'root',
        'password' => '你的MySQL密码',        // 本机 MySQL root 密码
        'database' => 'yilu_team',       // 团队项目数据库名
        'charset'  => 'utf8mb4',
    ],

    // 分页默认条数
    'page_size' => 10,
];
