<?php
/**
 * 文件名: App.php
 * 功能  : 框架核心 —— 应用启动与路由分发
 * 团队  : 一路纵队
 * 日期  : 2026-09-25
 * 版本  : v1.0
 * 说明  : 解析 URL，将请求分发到对应的控制器与方法（MVC 中的调度层）
 */

/**
 * 注册自动加载器：按类名在 core / controllers / models 目录中查找对应文件
 * 这样无需手动 require 每个类，框架自动按需加载
 */
spl_autoload_register(function ($class) {
    $dirs = [
        APP_ROOT . '/app/core/',
        APP_ROOT . '/app/controllers/',
        APP_ROOT . '/app/models/',
    ];
    foreach ($dirs as $dir) {
        $file = $dir . $class . '.php';
        if (file_exists($file)) {
            require_once $file;
            return;
        }
    }
});

class App
{
    /** 默认控制器 */
    protected $controller = 'Home';
    /** 默认方法 */
    protected $action = 'index';
    /** 参数数组 */
    protected $params = [];

    public function __construct()
    {
        $this->parseUrl();
    }

    /**
     * 解析 URL
     * 支持两种方式：
     *   1) ?c=控制器&a=方法&参数...
     *   2) PATH_INFO: /控制器/方法/参数1/参数2
     */
    private function parseUrl()
    {
        // 方式一：查询字符串路由（课程项目常用，无需服务器伪静态配置）
        if (isset($_GET['c'])) {
            $this->controller = ucfirst(strtolower($_GET['c']));
        }
        if (isset($_GET['a'])) {
            $this->action = strtolower($_GET['a']);
        }
        // 收集查询字符串中的其它参数（如 id、page）作为控制器方法参数
        foreach ($_GET as $key => $value) {
            if ($key !== 'c' && $key !== 'a') {
                $this->params[] = $value;
            }
        }

        // 方式二：PATH_INFO 路由（若服务器已开启 rewrite 或使用 php -S）
        if (isset($_SERVER['PATH_INFO']) && $_SERVER['PATH_INFO'] !== '' && $_SERVER['PATH_INFO'] !== '/') {
            $segments = explode('/', trim($_SERVER['PATH_INFO'], '/'));
            if (isset($segments[0]) && $segments[0] !== '') {
                $this->controller = ucfirst(strtolower($segments[0]));
            }
            if (isset($segments[1]) && $segments[1] !== '') {
                $this->action = strtolower($segments[1]);
            }
            $this->params = array_slice($segments, 2);
        }
    }

    /**
     * 运行应用：实例化控制器并调用方法
     */
    public function run()
    {
        $controllerFile = APP_ROOT . '/app/controllers/' . $this->controller . 'Controller.php';

        if (!file_exists($controllerFile)) {
            $this->render404("控制器不存在: {$this->controller}");
            return;
        }

        require_once $controllerFile;
        $controllerClass = $this->controller . 'Controller';

        if (!class_exists($controllerClass)) {
            $this->render404("控制器类不存在: {$controllerClass}");
            return;
        }

        $instance = new $controllerClass();

        if (!method_exists($instance, $this->action)) {
            $this->render404("方法不存在: {$this->controller}::{$this->action}");
            return;
        }

        // 调用目标方法，参数透传
        call_user_func_array([$instance, $this->action], $this->params);
    }

    /**
     * 404 页面
     */
    private function render404($message = '')
    {
        header('HTTP/1.1 404 Not Found');
        echo '<h1>404 Not Found</h1>';
        if ($message) {
            echo '<p>' . htmlspecialchars($message) . '</p>';
        }
    }
}
