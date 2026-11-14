<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the admin news list view.
 */

?>
<div class="admin-card">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h5 class="mb-0">资讯管理（共 <?php echo $total; ?> 篇）</h5>
        <a class="btn btn-success btn-sm" href="<?php echo View::url('adminNews', 'add'); ?>">+ 发布资讯</a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover table-sm mb-0">
            <thead><tr><th>ID</th><th>标题</th><th>分类</th><th>状态</th><th>发布时间</th><th>浏览</th><th>操作</th></tr></thead>
            <tbody>
            <?php foreach ($news as $n): ?>
                <tr>
                    <td><?php echo (int)$n['id']; ?></td>
                    <td><?php echo View::e($n['title']); ?></td>
                    <td><?php echo View::e($n['category']); ?></td>
                    <td><?php echo $n['status'] == 1 ? '<span class="badge bg-success">已发布</span>' : '<span class="badge bg-secondary">草稿</span>'; ?></td>
                    <td class="text-muted small"><?php echo View::e($n['publish_time']); ?></td>
                    <td><?php echo (int)$n['view_count']; ?></td>
                    <td>
                        <a class="btn btn-sm btn-outline-primary" href="<?php echo View::url('adminNews', 'edit', ['id' => $n['id']]); ?>">编辑</a>
                        <a class="btn btn-sm btn-outline-danger" href="<?php echo View::url('adminNews', 'delete', ['id' => $n['id']]); ?>" onclick="return confirm('确认删除？')">删除</a>
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
    <div class="d-flex justify-content-center mt-3"><?php echo View::pagination($total, 10, $page, View::url('adminNews', 'index')); ?></div>
</div>
