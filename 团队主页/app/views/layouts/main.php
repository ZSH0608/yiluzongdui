<?php
/**
 * 文件名: main.php
 * 功能  : 前台公共布局模板（MVC 的 V 层）
 * 团队  : 一路纵队
 * 日期  : 2026-09-25
 * 版本  : v1.0
 * 说明  : 包裹所有前台页面，$content 为具体页面内容
 */
?>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo isset($title) ? View::e($title) : '一路纵队'; ?></title>
    <link rel="stylesheet" href="<?php echo View::asset('css/style.css'); ?>">
</head>
<body>
<header class="site-header">
    <div class="container">
        <h1><a href="index.php">一路纵队</a></h1>
        <nav>
            <a href="index.php?c=home&a=index">首页</a>
            <a href="#">团队成员</a>
            <a href="#">留言板</a>
        </nav>
    </div>
</header>

<main class="site-main">
    <?php echo $content; ?>
</main>

<footer class="site-footer">
    <div class="container">
        <p>&copy; <?php echo date('Y'); ?> 一路纵队 · 互联网数据库开发课程设计</p>
    </div>
</footer>

<script src="<?php echo View::asset('js/main.js'); ?>"></script>
</body>
</html>
