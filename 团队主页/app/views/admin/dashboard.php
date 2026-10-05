<?php
/**
 * 文件名: dashboard.php
 * 功能  : 后台首页仪表盘视图
 * 团队  : 一路纵队
 * 日期  : 2026-10-03
 */
?>
<div class="row g-3">
    <?php
    $cards = [
        '参赛球队' => $stats['nations'],
        '参赛球员' => $stats['players'],
        '比赛场次' => $stats['matches'],
        '总进球'   => $stats['goals'],
        '待审核留言' => $stats['pending_messages'],
        '资讯数'   => $stats['news'],
    ];
    foreach ($cards as $label => $num): ?>
        <div class="col-6 col-md-4 col-lg-2">
            <div class="admin-card text-center">
                <div style="font-size:2rem;font-weight:800;color:#0b3d2e;"><?php echo $num; ?></div>
                <div class="text-muted small"><?php echo $label; ?></div>
            </div>
        </div>
    <?php endforeach; ?>
</div>
<div class="admin-card mt-4">
    <h5>欢迎使用一路纵队团队主页后台</h5>
    <p class="text-muted mb-0">左侧菜单可管理球队、球员、比赛、积分榜、资讯、留言、资源与管理员账号。</p>
</div>
