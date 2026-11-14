<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）、何熹淳（2410721）、阳雨洁（2412806）、张哲宇（2412101）
 * This is the frontend view of the homework download page.
 */

$sizeText = function ($bytes) {
    return $bytes >= 1048576 ? round($bytes / 1048576, 1) . ' MB' : max(1, round($bytes / 1024)) . ' KB';
};
?>
<div class="container">
    <h2 class="page-title">作业下载</h2>

    <h4 class="section-title">📁 团队作业（一路纵队）</h4>
    <div class="row g-3 mb-3">
        <?php foreach ($teamResources as $r): ?>
            <div class="col-12 col-md-4">
                <div class="card-custom">
                    <strong><?php echo View::e($r['title']); ?></strong>
                    <div class="text-muted small mb-2 text-break"><?php echo View::e($r['filename']); ?></div>
                    <?php if ($r['available']): ?>
                        <a class="btn btn-sm btn-outline-success" href="<?php echo View::e($r['file_path']); ?>">⬇ 下载</a>
                        <span class="text-muted small ms-1"><?php echo $sizeText($r['size']); ?></span>
                    <?php else: ?>
                        <span class="badge bg-secondary">待提交</span>
                    <?php endif; ?>
                </div>
            </div>
        <?php endforeach; ?>
    </div>

    <h4 class="section-title">📁 个人作业</h4>
    <div class="row g-3">
        <?php foreach ($personalGroups as $group): $m = $group['member']; ?>
            <div class="col-12 col-lg-6">
                <div class="card-custom">
                    <h5 class="mb-3">
                        <?php echo View::e($m['name']); ?>（<?php echo View::e($m['student_id']); ?>）
                        <span class="badge <?php echo $m['role'] === '队长' ? 'bg-warning text-dark' : 'bg-light text-dark border'; ?> ms-1"><?php echo View::e($m['role']); ?></span>
                    </h5>
                    <ul class="list-group list-group-flush">
                        <?php foreach ($group['items'] as $r): ?>
                            <li class="list-group-item d-flex justify-content-between align-items-center px-0">
                                <span><?php echo View::e($r['title']); ?></span>
                                <?php if ($r['available']): ?>
                                    <span class="text-nowrap">
                                        <span class="text-muted small me-1"><?php echo $sizeText($r['size']); ?></span>
                                        <a class="btn btn-sm btn-outline-success" href="<?php echo View::e($r['file_path']); ?>">⬇ 下载</a>
                                    </span>
                                <?php else: ?>
                                    <span class="badge bg-secondary">待提交</span>
                                <?php endif; ?>
                            </li>
                        <?php endforeach; ?>
                    </ul>
                </div>
            </div>
        <?php endforeach; ?>
    </div>

    <?php if (!empty($otherResources)): ?>
        <h4 class="section-title">📁 其他资源</h4>
        <div class="row g-3">
            <?php foreach ($otherResources as $r): ?>
                <div class="col-12 col-md-4">
                    <div class="card-custom">
                        <strong><?php echo View::e($r['title']); ?></strong>
                        <div class="text-muted small mb-2"><?php echo View::e($r['owner']); ?> · <?php echo View::e($r['upload_time']); ?></div>
                        <a class="btn btn-sm btn-outline-success" href="<?php echo View::e($r['file_path']); ?>">⬇ 下载</a>
                    </div>
                </div>
            <?php endforeach; ?>
        </div>
    <?php endif; ?>
</div>
