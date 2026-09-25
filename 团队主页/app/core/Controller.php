<?php
/**
 * 文件名: Controller.php
 * 功能  : MVC 框架 —— 控制器基类（C 层）
 * 团队  : 一路纵队
 * 日期  : 2026-09-25
 * 版本  : v1.0
 * 说明  : 所有业务控制器继承本类，提供视图渲染、重定向、JSON 输出等通用能力
 */

class Controller
{
    /**
     * 渲染视图（MVC 中的 V 层入口）
     * @param string $view  视图文件相对路径，如 'front/home/index'
     * @param array  $data  传递给视图的数据
     * @param string $layout 使用的布局模板，如 'layouts/main'
     */
    protected function render($view, $data = [], $layout = 'layouts/main')
    {
        // 把数据数组解包为独立变量，便于视图直接使用
        extract($data, EXTR_SKIP);

        // 开启输出缓冲，捕获视图内容
        ob_start();
        $viewFile = APP_ROOT . '/app/views/' . $view . '.php';
        if (!file_exists($viewFile)) {
            die("视图不存在: {$view}");
        }
        include $viewFile;
        $content = ob_get_clean();

        // 包裹到布局模板中
        $layoutFile = APP_ROOT . '/app/views/' . $layout . '.php';
        if (file_exists($layoutFile)) {
            include $layoutFile;
        } else {
            echo $content;
        }
    }

    /**
     * 输出 JSON（用于 AJAX 接口）
     */
    protected function json($data)
    {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode($data, JSON_UNESCAPED_UNICODE);
        exit;
    }

    /**
     * 页面重定向
     */
    protected function redirect($url)
    {
        header('Location: ' . $url);
        exit;
    }

    /**
     * 返回上一页
     */
    protected function back()
    {
        $url = isset($_SERVER['HTTP_REFERER']) ? $_SERVER['HTTP_REFERER'] : '/';
        $this->redirect($url);
    }
}
