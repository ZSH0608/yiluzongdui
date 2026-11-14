<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the front controller entry that boots the MVC app.
 */

define('APP_ROOT', dirname(__DIR__));

// 开启会话（后台登录、留言等使用）
session_start();

// 加载框架核心类
require_once APP_ROOT . '/app/core/App.php';

// 启动应用，完成路由分发
$app = new App();
$app->run();
