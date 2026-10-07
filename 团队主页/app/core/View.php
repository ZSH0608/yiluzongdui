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

    /** 未随项目上传的球员图片使用内置插画，避免头像和备用图片同时 404。 */
    public static function playerAvatar($id)
    {
        $path = 'uploads/avatars/' . (int)$id . '.svg';
        return self::asset(is_file(APP_ROOT . '/public/assets/' . $path)
            ? $path : 'images/player-placeholder.svg');
    }

    /**
     * 生成控制器/方法路由链接
     * @param string $controller 控制器名（小写，如 nation）
     * @param string $action     方法名（如 index）
     * @param array  $params     额外参数
     */
    public static function url($controller, $action, $params = [])
    {
        $query = http_build_query(array_merge(['c' => $controller, 'a' => $action], $params));
        return 'index.php?' . $query;
    }

    /**
     * 生成分页 HTML（Bootstrap 5 风格，保留 c/a 参数）
     * @param int    $total    总记录数
     * @param int    $pageSize 每页条数
     * @param int    $page     当前页
     * @param string $baseUrl  分页链接前缀（含 ?c=&a=）
     */
    public static function pagination($total, $pageSize, $page, $baseUrl = 'index.php')
    {
        $totalPages = max(1, (int)ceil($total / $pageSize));
        if ($totalPages <= 1) {
            return '';
        }
        $html = '<nav aria-label="分页"><ul class="pagination">';
        for ($i = 1; $i <= $totalPages; $i++) {
            $active = $i == $page ? ' active' : '';
            $html .= '<li class="page-item' . $active . '"><a class="page-link" href="' . $baseUrl . '&page=' . $i . '">' . $i . '</a></li>';
        }
        $html .= '</ul></nav>';
        return $html;
    }
}
