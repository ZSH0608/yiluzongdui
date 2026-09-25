<?php
/**
 * 文件名: View.php
 * 功能  : MVC 框架 —— 视图辅助类（V 层），提供公共模板函数
 * 团队  : 一路纵队
 * 日期  : 2026-09-25
 * 版本  : v1.0
 * 说明  : 提供 HTML 转义、分页等视图层通用工具，视图文件中可直接调用
 */

class View
{
    /**
     * HTML 转义，防止 XSS
     */
    public static function e($str)
    {
        return htmlspecialchars((string)$str, ENT_QUOTES, 'UTF-8');
    }

    /**
     * 生成站点资源路径（相对 public 目录）
     */
    public static function asset($path)
    {
        return 'assets/' . ltrim($path, '/');
    }

    /**
     * 生成分页 HTML（简单版）
     * @param int $total    总记录数
     * @param int $pageSize 每页条数
     * @param int $page     当前页
     */
    public static function pagination($total, $pageSize, $page)
    {
        $totalPages = max(1, (int)ceil($total / $pageSize));
        $html = '<nav><ul class="pagination">';
        for ($i = 1; $i <= $totalPages; $i++) {
            $active = $i == $page ? ' class="active"' : '';
            $html .= "<li{$active}><a href=\"?page={$i}\">{$i}</a></li>";
        }
        $html .= '</ul></nav>';
        return $html;
    }
}
