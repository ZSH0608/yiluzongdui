<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the admin match list view.
 */

?>
<div class="admin-card">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h5 class="mb-0">比赛管理（<?php echo count($matches); ?> 场）</h5>
        <a class="btn btn-success btn-sm" href="<?php echo View::url('adminMatch', 'add'); ?>">+ 添加比赛</a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover table-sm mb-0">
            <thead><tr><th>ID</th><th>阶段</th><th>主队</th><th>比分</th><th>客队</th><th>时间</th><th>操作</th></tr></thead>
            <tbody>
            <?php foreach ($matches as $m): ?>
                <tr>
                    <td><?php echo (int)$m['id']; ?></td>
                    <td><span class="tag tag-stage"><?php echo View::e($m['stage']); ?></span></td>
                    <td><?php echo View::e($m['home_name']); ?></td>
                    <td class="fw-bold"><?php echo (int)$m['home_score']; ?> : <?php echo (int)$m['away_score']; ?></td>
                    <td><?php echo View::e($m['away_name']); ?></td>
                    <td class="text-muted small"><?php echo View::e($m['match_time']); ?></td>
                    <td>
                        <a class="btn btn-sm btn-outline-primary" href="<?php echo View::url('adminMatch', 'edit', ['id' => $m['id']]); ?>">编辑</a>
                        <a class="btn btn-sm btn-outline-danger" href="<?php echo View::url('adminMatch', 'delete', ['id' => $m['id']]); ?>" onclick="return confirm('确认删除？')">删除</a>
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</div>
