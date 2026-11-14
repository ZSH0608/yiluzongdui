<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）、何熹淳（2410721）
 * This is the admin guestbook moderation view.
 */

$statusLabels = [0 => '待审核', 1 => '已通过', 2 => '已驳回'];
?>
<div class="admin-card">
    <h5 class="mb-3">留言审核</h5>
    <div class="mb-3">
        <?php foreach ($statusLabels as $s => $label): ?>
            <a class="btn btn-sm <?php echo $status === $s ? 'btn-success' : 'btn-outline-success'; ?>" href="<?php echo View::url('adminMessage', 'index', ['status' => $s]); ?>"><?php echo $label; ?></a>
        <?php endforeach; ?>
    </div>

    <?php foreach ($messages as $m): ?>
        <div class="admin-card mb-2" style="box-shadow:none;border:1px solid #e5e7eb;">
            <div class="d-flex justify-content-between">
                <strong><?php echo View::e($m['nickname']); ?></strong>
                <span class="text-muted small"><?php echo View::e($m['created_at']); ?><?php echo $m['email'] ? ' · ' . View::e($m['email']) : ''; ?></span>
            </div>
            <p class="mt-2 mb-1"><?php echo nl2br(View::e($m['content'])); ?></p>
            <?php if ($m['reply']): ?><div class="text-success small mb-1"><strong>已回复：</strong><?php echo View::e($m['reply']); ?></div><?php endif; ?>
            <div class="mt-2">
                <?php if ($m['status'] == 0): ?>
                    <a class="btn btn-sm btn-success" href="<?php echo View::url('adminMessage', 'approve', ['id' => $m['id']]); ?>">通过</a>
                    <a class="btn btn-sm btn-outline-danger" href="<?php echo View::url('adminMessage', 'reject', ['id' => $m['id']]); ?>">驳回</a>
                <?php endif; ?>
                <?php if ($m['status'] == 1): ?>
                    <form class="d-inline" method="post" action="<?php echo View::url('adminMessage', 'reply', ['id' => $m['id']]); ?>">
                        <input class="form-control form-control-sm d-inline-block" style="width:320px;" name="reply" placeholder="回复内容" value="<?php echo View::e($m['reply']); ?>">
                        <button class="btn btn-sm btn-outline-primary">回复</button>
                    </form>
                <?php endif; ?>
                <a class="btn btn-sm btn-outline-danger" href="<?php echo View::url('adminMessage', 'delete', ['id' => $m['id']]); ?>" onclick="return confirm('确认删除？')">删除</a>
            </div>
        </div>
    <?php endforeach; ?>

    <div class="d-flex justify-content-center"><?php echo View::pagination($total, 10, $page, View::url('adminMessage', 'index', ['status' => $status])); ?></div>
</div>
