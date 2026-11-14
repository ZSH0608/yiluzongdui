<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the admin resource list view.
 */

?>
<div class="admin-card">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h5 class="mb-0">资源管理（<?php echo count($resources); ?> 个）</h5>
        <a class="btn btn-success btn-sm" href="<?php echo View::url('adminResource', 'add'); ?>">+ 添加资源</a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover table-sm mb-0">
            <thead><tr><th>ID</th><th>标题</th><th>类型</th><th>提交人</th><th>路径</th><th>操作</th></tr></thead>
            <tbody>
            <?php foreach ($resources as $r): ?>
                <tr>
                    <td><?php echo (int)$r['id']; ?></td>
                    <td><?php echo View::e($r['title']); ?></td>
                    <td><?php echo $r['type'] == 1 ? '<span class="badge bg-primary">团队作业</span>' : '<span class="badge bg-info">个人作业</span>'; ?></td>
                    <td><?php echo View::e($r['owner']); ?></td>
                    <td class="text-muted small"><?php echo View::e($r['file_path']); ?></td>
                    <td>
                        <a class="btn btn-sm btn-outline-primary" href="<?php echo View::url('adminResource', 'edit', ['id' => $r['id']]); ?>">编辑</a>
                        <a class="btn btn-sm btn-outline-danger" href="<?php echo View::url('adminResource', 'delete', ['id' => $r['id']]); ?>" onclick="return confirm('确认删除？')">删除</a>
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</div>
