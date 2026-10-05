<?php
/**
 * 文件名: Model.php
 * 功能  : MVC 框架 —— 模型基类（M 层），封装 PDO 数据库操作
 * 团队  : 一路纵队
 * 日期  : 2026-09-25
 * 版本  : v1.0
 * 说明  : 所有数据模型继承本类，提供查询、插入、更新、删除等通用方法
 */

require_once APP_ROOT . '/app/config/database.php';

class Model
{
    /** @var PDO 数据库连接实例（静态共享） */
    protected static $pdo = null;

    /** 子类需要指定对应的数据表名 */
    protected $table = '';

    public function __construct()
    {
        if (self::$pdo === null) {
            self::$pdo = Database::getConnection();
        }
    }

    /**
     * 执行查询并返回全部结果
     * @param string $sql    SQL 语句（支持占位符 ?）
     * @param array  $params 绑定参数
     */
    protected function query($sql, $params = [])
    {
        $stmt = self::$pdo->prepare($sql);
        $stmt->execute($params);
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    /**
     * 查询单行记录
     */
    protected function queryOne($sql, $params = [])
    {
        $stmt = self::$pdo->prepare($sql);
        $stmt->execute($params);
        return $stmt->fetch(PDO::FETCH_ASSOC);
    }

    /**
     * 执行写操作（增删改），返回受影响行数
     */
    protected function execute($sql, $params = [])
    {
        $stmt = self::$pdo->prepare($sql);
        $stmt->execute($params);
        return $stmt->rowCount();
    }

    /**
     * 插入数据，返回自增主键
     */
    public function insert(array $data)
    {
        $fields = array_keys($data);
        $placeholders = array_fill(0, count($fields), '?');
        $sql = "INSERT INTO `{$this->table}` (`" . implode('`,`', $fields) . "`) VALUES (" . implode(',', $placeholders) . ")";
        $stmt = self::$pdo->prepare($sql);
        $stmt->execute(array_values($data));
        return self::$pdo->lastInsertId();
    }

    /**
     * 按条件查询该表全部字段
     * @param string $where   WHERE 条件，如 "status = ?"
     * @param array  $params  绑定参数
     */
    public function findAll($where = '1=1', $params = [], $order = 'id DESC')
    {
        return $this->query("SELECT * FROM `{$this->table}` WHERE {$where} ORDER BY {$order}", $params);
    }

    /**
     * 按主键查询单条
     */
    public function findById($id)
    {
        return $this->queryOne("SELECT * FROM `{$this->table}` WHERE id = ?", [$id]);
    }

    /**
     * 统计记录数
     */
    public function count($where = '1=1', $params = [])
    {
        $row = $this->queryOne("SELECT COUNT(*) AS c FROM `{$this->table}` WHERE {$where}", $params);
        return (int)$row['c'];
    }

    /**
     * 更新记录
     */
    public function update(array $data, $where, $params = [])
    {
        $sets = [];
        foreach ($data as $k => $v) {
            $sets[] = "`{$k}` = ?";
        }
        $sql = "UPDATE `{$this->table}` SET " . implode(',', $sets) . " WHERE {$where}";
        return $this->execute($sql, array_merge(array_values($data), $params));
    }

    /**
     * 删除记录
     */
    public function delete($where, $params = [])
    {
        return $this->execute("DELETE FROM `{$this->table}` WHERE {$where}", $params);
    }
}
