<?php
/**
 * 文件名: detail.php
 * 功能  : 球队详情视图（国旗 + 信息 + 阵容卡片）
 * 团队  : 一路纵队
 * 日期  : 2026-10-04
 */
?>
<div class="container">
    <h2 class="page-title">
        <img src="<?php echo View::e($nation['flag']); ?>" class="nation-flag-lg" alt="">
        <?php echo View::e($nation['name_cn']); ?> <small class="text-muted"><?php echo View::e($nation['name_en']); ?></small>
    </h2>
    <div class="card-custom mb-4">
        <div class="row">
            <div class="col-md-4"><strong>所属大洲</strong>：<?php echo Translate::conf($nation['confederation']); ?></div>
            <div class="col-md-4"><strong>FIFA 排名</strong>：第 <?php echo (int)$nation['fifa_rank']; ?> 位</div>
            <div class="col-md-4"><strong>主教练</strong>：<?php echo View::e($nation['coach']); ?></div>
        </div>
    </div>

    <h3 class="section-title">👥 球队阵容（<?php echo count($players); ?> 人）</h3>
    <div class="row g-3">
        <?php foreach ($players as $p): ?>
            <div class="col-6 col-md-3 col-lg-2">
                <a class="card-custom text-center d-block h-100" href="<?php echo View::url('player', 'detail', ['id' => $p['id']]); ?>">
                    <img src="<?php echo View::asset('uploads/avatars/' . $p['id'] . '.svg'); ?>" onerror="this.onerror=null;this.src='<?php echo View::asset('uploads/avatars/default.svg'); ?>';" class="player-avatar" alt="">
                    <div class="fw-bold small"><?php echo Translate::player($p['name']); ?></div>
                    <div class="text-muted small"><?php echo View::e($p['number'] ?: '—'); ?>号 · <?php echo View::e($p['position']); ?></div>
                </a>
            </div>
        <?php endforeach; ?>
    </div>
    <a class="btn btn-outline-secondary mt-3" href="<?php echo View::url('nation', 'index'); ?>">← 返回球队列表</a>
</div>
