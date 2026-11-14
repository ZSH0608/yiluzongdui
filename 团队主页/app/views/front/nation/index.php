<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the nation list page view.
 */

?>
<div class="container">
    <h2 class="page-title">参赛球队（48 队 · 12 组）</h2>
    <?php foreach ($groups as $g): ?>
        <?php $gn = $g['group_name']; ?>
        <h4 class="section-title"><?php echo View::e($gn); ?> 组</h4>
        <div class="row g-3 mb-3">
            <?php foreach ($nations[$gn] as $n): ?>
                <div class="col-6 col-md-3">
                    <a class="nation-card d-block h-100" href="<?php echo View::url('nation', 'detail', ['id' => $n['id']]); ?>">
                        <img class="nation-card-flag" src="<?php echo View::e(View::flagSrc($n['flag'], $n['name_cn'])); ?>" alt="<?php echo View::e($n['name_cn']); ?>国旗">
                        <div class="fw-bold"><?php echo View::e($n['name_cn']); ?> <small class="text-muted"><?php echo View::e($n['name_en']); ?></small></div>
                        <div class="small">所属大洲：<?php echo Translate::conf($n['confederation']); ?></div>
                        <div class="small">FIFA 排名：第 <?php echo (int)$n['fifa_rank']; ?> 位</div>
                    </a>
                </div>
            <?php endforeach; ?>
        </div>
    <?php endforeach; ?>
</div>
