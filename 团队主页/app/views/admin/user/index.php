<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the admin user list view.
 */

?>
<div class="admin-card">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h5 class="mb-0">管理员管理</h5>
        <a class="btn btn-success btn-sm" href="<?php echo View::url('adminUser', 'add'); ?>">+ 添加管理员</a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover table-sm mb-0">
            <thead><tr><th>ID</th><th>用户名</th><th>姓名</th><th>角色</th><th>状态</th><th>操作</th></tr></thead>
            <tbody>
            <?php foreach ($admins as $a): ?>
                <tr>
                    <td><?php echo (int)$a['id']; ?></td>
                    <td><?php echo View::e($a['username']); ?></td>
                    <td><?php echo View::e($a['real_name']); ?></td>
                    <td><?php echo $a['role'] == 1 ? '超级管理员' : '编辑'; ?></td>
                    <td><?php echo $a['status'] == 1 ? '<span class="badge bg-success">启用</span>' : '<span class="badge bg-secondary">禁用</span>'; ?></td>
                    <td>
                        <a class="btn btn-sm btn-outline-primary" href="<?php echo View::url('adminUser', 'edit', ['id' => $a['id']]); ?>">编辑</a>
                        <a class="btn btn-sm btn-outline-danger" href="<?php echo View::url('adminUser', 'delete', ['id' => $a['id']]); ?>" onclick="return confirm('确认删除？')">删除</a>
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</div>
