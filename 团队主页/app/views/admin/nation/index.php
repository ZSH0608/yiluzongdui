<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the admin nation list view.
 */

?>
<div class="admin-card">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h5 class="mb-0">球队管理（<?php echo count($nations); ?> 队）</h5>
        <a class="btn btn-success btn-sm" href="<?php echo View::url('adminNation', 'add'); ?>">+ 添加球队</a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover table-sm mb-0">
            <thead><tr><th>ID</th><th>中文名</th><th>英文名</th><th>小组</th><th>大洲</th><th>FIFA排名</th><th>主教练</th><th>操作</th></tr></thead>
            <tbody>
            <?php foreach ($nations as $n): ?>
                <tr>
                    <td><?php echo (int)$n['id']; ?></td>
                    <td><?php echo View::e($n['name_cn']); ?></td>
                    <td><?php echo View::e($n['name_en']); ?></td>
                    <td><?php echo View::e($n['group_name'] ?: '—'); ?></td>
                    <td><?php echo View::e($n['confederation']); ?></td>
                    <td><?php echo (int)$n['fifa_rank']; ?></td>
                    <td><?php echo View::e($n['coach']); ?></td>
                    <td>
                        <a class="btn btn-sm btn-outline-primary" href="<?php echo View::url('adminNation', 'edit', ['id' => $n['id']]); ?>">编辑</a>
                        <a class="btn btn-sm btn-outline-danger" href="<?php echo View::url('adminNation', 'delete', ['id' => $n['id']]); ?>" onclick="return confirm('确认删除该球队？')">删除</a>
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</div>
