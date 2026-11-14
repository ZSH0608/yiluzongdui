<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the team introduction page view.
 */

?>
<div class="container">
    <h2 class="page-title">团队介绍</h2>
    <div class="card-custom mb-4">
        <h3 class="text-dark"><?php echo View::e($team['team_name']); ?></h3>
        <p class="text-muted">口号：<?php echo View::e($team['slogan']); ?></p>
        <p><?php echo nl2br(View::e($team['description'])); ?></p>
        <?php if ($team['founded_at']): ?>
            <p class="text-muted small mb-0">成立日期：<?php echo View::e($team['founded_at']); ?></p>
        <?php endif; ?>
    </div>

    <h3 class="section-title">👥 团队成员</h3>
    <div class="row g-3">
        <?php foreach ($members as $m): ?>
            <div class="col-6 col-md-4 col-lg-3">
                <div class="card-custom text-center h-100">
                    <?php $memberAvatar = View::memberAvatar($m['avatar'] ?? ''); ?>
                    <div class="avatar-circle<?php echo $memberAvatar ? ' has-photo' : ''; ?>">
                        <?php if ($memberAvatar): ?>
                            <img src="<?php echo View::e($memberAvatar); ?>" alt="<?php echo View::e($m['name']); ?>头像">
                        <?php else: ?>
                            <?php echo mb_substr(View::e($m['name']), 0, 1); ?>
                        <?php endif; ?>
                    </div>
                    <div class="fw-bold"><?php echo View::e($m['name']); ?></div>
                    <div class="text-muted small mb-1"><?php echo View::e($m['role']); ?></div>
                    <?php if ($m['student_id']): ?><div class="text-muted small"><?php echo View::e($m['student_id']); ?></div><?php endif; ?>
                    <a class="btn btn-sm btn-outline-success mt-2" href="<?php echo View::url('team', 'detail', ['id' => $m['id']]); ?>">查看详情</a>
                </div>
            </div>
        <?php endforeach; ?>
    </div>
</div>
