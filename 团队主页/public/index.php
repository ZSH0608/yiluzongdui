<?php
/**
 * 文件名: index.php
 * 功能  : 项目统一入口文件（前端控制器），负责加载框架、路由分发请求
 * 团队  : 一路纵队
 * 日期  : 2026-09-25
 * 版本  : v1.0
 * 说明  : 所有请求都经过本文件，通过 ?c=控制器&a=方法 或 PATH_INFO 方式分发
 */

// 定义项目根目录（供后续 include 使用）
define('APP_ROOT', dirname(__DIR__));

// 开启会话（后台登录、留言等使用）
session_start();

// 加载框架核心类
require_once APP_ROOT . '/app/core/App.php';

// 启动应用，完成路由分发
$app = new App();
$app->run();
