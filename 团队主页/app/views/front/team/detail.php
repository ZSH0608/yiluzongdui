<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）、何熹淳（2410721）
 * This is the team member detail page view.
 */

?>
<div class="container">
    <h2 class="page-title">成员详情</h2>
    <div class="card-custom">
        <div class="row">
            <div class="col-md-3 text-center">
                <?php $memberAvatar = View::memberAvatar($member['avatar'] ?? ''); ?>
                <div class="avatar-circle avatar-circle-lg mx-auto<?php echo $memberAvatar ? ' has-photo' : ''; ?>">
                    <?php if ($memberAvatar): ?>
                        <img src="<?php echo View::e($memberAvatar); ?>" alt="<?php echo View::e($member['name']); ?>头像">
                    <?php else: ?>
                        <?php echo mb_substr(View::e($member['name']), 0, 1); ?>
                    <?php endif; ?>
                </div>
            </div>
            <div class="col-md-9">
                <h3><?php echo View::e($member['name']); ?> <span class="badge bg-success"><?php echo View::e($member['role']); ?></span></h3>
                <table class="table">
                    <tr><th style="width:120px;">学号</th><td><?php echo View::e($member['student_id'] ?: '—'); ?></td></tr>
                    <?php if ($member['email']): ?><tr><th>邮箱</th><td><?php echo View::e($member['email']); ?></td></tr><?php endif; ?>
                    <tr><th>个人主页</th><td><?php echo $member['github'] ? '<a href="' . View::e($member['github']) . '" target="_blank">' . View::e($member['github']) . '</a>' : '—'; ?></td></tr>
                </table>
            </div>
        </div>
        <h5 class="mt-3">个人简介</h5>
        <p><?php echo nl2br(View::e($member['intro'] ?: '暂无简介')); ?></p>
        <a class="btn btn-outline-secondary" href="<?php echo View::url('team', 'index'); ?>">← 返回团队</a>
    </div>
</div>
