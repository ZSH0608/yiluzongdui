<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the main layout of frontend web.
 */

$current = $_GET['c'] ?? 'home';
$isHome  = ($current === 'home' || $current === '');
$navItems = [
    '首页'     => 'index.php',
    '团队'     => View::url('team', 'index'),
    '球队'     => View::url('nation', 'index'),
    '赛程'     => View::url('match', 'index'),
    '积分榜'   => View::url('standing', 'index'),
    '射手榜'   => View::url('goal', 'index'),
    '数据大屏' => View::url('chart', 'screen'),
    '资讯'     => View::url('news', 'index'),
    '留言板'   => View::url('message', 'index'),
    '作业下载' => View::url('resource', 'index'),
];
?>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo isset($title) ? View::e($title) : '一路纵队'; ?></title>
    <link rel="stylesheet" href="<?php echo View::asset('lib/bootstrap.min.css'); ?>">
    <link rel="stylesheet" href="<?php echo View::asset('css/style.css'); ?>">
</head>
<body class="<?php echo $isHome ? 'is-home' : ''; ?>">
<nav class="navbar navbar-expand-lg site-navbar">
    <div class="container">
        <a class="navbar-brand fw-bold" href="index.php">
            ⚽ 一路纵队
            <span class="logo-anim" aria-hidden="true">
                <svg width="40" height="16" viewBox="0 0 44 16">
                    <circle class="lf lf1" cx="7" cy="9" r="3.5" fill="#ffc107"/>
                    <circle class="lf lf2" cx="19" cy="9" r="3" fill="currentColor"/>
                    <circle class="lf lf3" cx="30" cy="9" r="2.5" fill="currentColor"/>
                    <circle class="lf lf4" cx="40" cy="9" r="2" fill="currentColor"/>
                </svg>
            </span>
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav" aria-label="菜单">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="mainNav">
            <ul class="navbar-nav ms-auto">
                <?php foreach ($navItems as $label => $url): ?>
                    <li class="nav-item"><a class="nav-link" href="<?php echo $url; ?>"><?php echo $label; ?></a></li>
                <?php endforeach; ?>
            </ul>
        </div>
    </div>
</nav>

<main class="site-main">
    <?php echo $content; ?>
</main>

<footer class="site-footer text-center py-4">
    <div class="container">
        <p class="mb-0">&copy; <?php echo date('Y'); ?> 一路纵队 · 南开大学《互联网数据库开发》课程设计</p>
    </div>
</footer>

<script src="<?php echo View::asset('lib/bootstrap.bundle.min.js'); ?>"></script>
<script src="<?php echo View::asset('lib/echarts.min.js'); ?>"></script>
<script src="<?php echo View::asset('js/main.js'); ?>"></script>
</body>
</html>
