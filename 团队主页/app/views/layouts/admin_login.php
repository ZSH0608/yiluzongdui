<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the layout of the admin login page.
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
