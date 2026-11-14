<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the nation detail and squad page view.
 */

?>
<div class="container">
    <h2 class="page-title">
        <img src="<?php echo View::e(View::flagSrc($nation['flag'], $nation['name_cn'])); ?>" class="nation-flag-lg" alt="<?php echo View::e($nation['name_cn']); ?>国旗">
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
                <?php $photoCredit = View::playerPhotoCredit($p['id']); ?>
                <div class="card-custom text-center h-100">
                    <a class="d-block text-dark text-decoration-none" href="<?php echo View::url('player', 'detail', ['id' => $p['id']]); ?>">
                        <img src="<?php echo View::playerAvatar($p['id']); ?>" class="player-avatar" alt="<?php echo View::e(Translate::player($p['name'])); ?>球员照片" loading="lazy">
                        <div class="fw-bold small"><?php echo Translate::player($p['name']); ?></div>
                        <div class="text-muted small"><?php echo View::e($p['number'] ?: '—'); ?>号 · <?php echo View::e($p['position']); ?></div>
                    </a>
                    <?php if ($photoCredit): ?>
                        <a class="player-photo-credit" href="<?php echo View::e($photoCredit['source_url']); ?>" target="_blank" rel="noopener noreferrer">
                            图片：<?php echo View::e($photoCredit['artist']); ?> · <?php echo View::e($photoCredit['license']); ?>
                        </a>
                    <?php endif; ?>
                </div>
            </div>
        <?php endforeach; ?>
    </div>
    <a class="btn btn-outline-secondary mt-3" href="<?php echo View::url('nation', 'index'); ?>">← 返回球队列表</a>
</div>
