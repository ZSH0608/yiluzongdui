<?php
/**
 * 文件名: admin.php
 * 功能  : 后台公共布局（AdminLTE 风格：左侧菜单 + 顶部栏 + 内容区）
 * 团队  : 一路纵队
 * 日期  : 2026-10-03
 * 版本  : v2.0
 */
$menuItems = [
    '仪表盘'    => View::url('admin', 'index'),
    '团队管理'  => View::url('adminTeam', 'index'),
    '球队管理'  => View::url('adminNation', 'index'),
    '球员管理'  => View::url('adminPlayer', 'index'),
    '比赛管理'  => View::url('adminMatch', 'index'),
    '积分榜'    => View::url('adminStanding', 'index'),
    '资讯管理'  => View::url('adminNews', 'index'),
    '留言审核'  => View::url('adminMessage', 'index'),
    '资源管理'  => View::url('adminResource', 'index'),
    '管理员'    => View::url('adminUser', 'index'),
];
?>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo isset($title) ? View::e($title) : '后台管理'; ?></title>
    <link rel="stylesheet" href="<?php echo View::asset('lib/bootstrap.min.css'); ?>">
    <link rel="stylesheet" href="<?php echo View::asset('css/style.css'); ?>">
</head>
<body>
<div class="d-flex admin-wrap">
    <aside class="admin-sidebar">
        <div class="admin-brand">⚽ 一路纵队后台</div>
        <nav class="admin-menu">
            <?php foreach ($menuItems as $label => $url): ?>
                <a class="admin-menu-link" href="<?php echo $url; ?>"><?php echo $label; ?></a>
            <?php endforeach; ?>
        </nav>
    </aside>
    <div class="admin-main flex-grow-1">
        <header class="admin-topbar d-flex justify-content-between align-items-center">
            <span class="fw-bold"><?php echo isset($title) ? View::e($title) : '后台管理'; ?></span>
            <div>
                <span class="me-3">欢迎，<?php echo View::e($_SESSION['admin_name'] ?? ''); ?></span>
                <a class="btn btn-sm btn-outline-light" href="<?php echo View::url('admin', 'logout'); ?>">退出登录</a>
                <a class="btn btn-sm btn-outline-light ms-1" href="index.php">前台</a>
            </div>
        </header>
        <div class="admin-content p-4">
            <?php echo $content; ?>
        </div>
    </div>
</div>
<script src="<?php echo View::asset('lib/bootstrap.bundle.min.js'); ?>"></script>
</body>
</html>
