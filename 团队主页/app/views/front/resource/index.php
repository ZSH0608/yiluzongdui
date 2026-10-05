<?php
/**
 * 文件名: index.php
 * 功能  : 作业下载视图
 * 团队  : 一路纵队
 * 日期  : 2026-10-03
 */
?>
<div class="container">
    <h2 class="page-title">作业下载</h2>

    <h4 class="section-title">📁 团队作业</h4>
    <div class="row g-3 mb-3">
        <?php foreach ($teamResources as $r): ?>
            <div class="col-12 col-md-4">
                <div class="card-custom">
                    <strong><?php echo View::e($r['title']); ?></strong>
                    <div class="text-muted small mb-2"><?php echo View::e($r['upload_time']); ?></div>
                    <a class="btn btn-sm btn-outline-success" href="<?php echo View::e($r['file_path']); ?>">⬇ 下载</a>
                </div>
            </div>
        <?php endforeach; ?>
    </div>

    <h4 class="section-title">📁 个人作业</h4>
    <div class="row g-3">
        <?php foreach ($personalResources as $r): ?>
            <div class="col-12 col-md-4">
                <div class="card-custom">
                    <strong><?php echo View::e($r['title']); ?></strong>
                    <div class="text-muted small mb-2"><?php echo View::e($r['upload_time']); ?></div>
                    <a class="btn btn-sm btn-outline-success" href="<?php echo View::e($r['file_path']); ?>">⬇ 下载</a>
                </div>
            </div>
        <?php endforeach; ?>
    </div>
</div>
