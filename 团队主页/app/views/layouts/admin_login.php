<?php
/**
 * 文件名: admin_login.php
 * 功能  : 后台登录页布局
 * 团队  : 一路纵队
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
?>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo isset($title) ? View::e($title) : '登录'; ?></title>
    <link rel="stylesheet" href="<?php echo View::asset('lib/bootstrap.min.css'); ?>">
    <link rel="stylesheet" href="<?php echo View::asset('css/style.css'); ?>">
</head>
<body class="login-body">
    <?php echo $content; ?>
    <script src="<?php echo View::asset('lib/bootstrap.bundle.min.js'); ?>"></script>
</body>
</html>
