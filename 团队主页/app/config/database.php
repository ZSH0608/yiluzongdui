<?php
/**
 * 文件名: database.php
 * 功能  : 数据库连接类（单例 PDO 连接）
 * 团队  : 一路纵队
 * 日期  : 2026-09-25
 * 版本  : v1.0
 * 说明  : 读取 config.php 中的数据库配置，建立并复用 PDO 连接
 */

class Database
{
    /** @var PDO|null 单例连接 */
    private static $instance = null;

    /**
     * 获取 PDO 连接（单例）
     * @return PDO
     */
    public static function getConnection()
    {
        if (self::$instance === null) {
            $config = require APP_ROOT . '/app/config/config.php';
            $db = $config['db'];

            $dsn = sprintf(
                'mysql:host=%s;port=%s;dbname=%s;charset=%s',
                $db['host'], $db['port'], $db['database'], $db['charset']
            );

            try {
                self::$instance = new PDO($dsn, $db['username'], $db['password'], [
                    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION, // 异常模式
                    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,        // 关联数组
                    PDO::ATTR_EMULATE_PREPARES   => false,                  // 真实预处理，防 SQL 注入
                ]);
            } catch (PDOException $e) {
                die('数据库连接失败: ' . $e->getMessage());
            }
        }
        return self::$instance;
    }
}
