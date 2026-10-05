<?php
/**
 * 文件名: index.php
 * 功能  : 后台球员列表视图
 * 团队  : 一路纵队
 * 日期  : 2026-10-03
 */
?>
<div class="admin-card">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h5 class="mb-0">球员管理（共 <?php echo $total; ?> 人）</h5>
        <a class="btn btn-success btn-sm" href="<?php echo View::url('adminPlayer', 'add'); ?>">+ 添加球员</a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover table-sm mb-0">
            <thead><tr><th>ID</th><th>姓名</th><th>球队</th><th>位置</th><th>俱乐部</th><th>身价(万欧)</th><th>操作</th></tr></thead>
            <tbody>
            <?php foreach ($players as $p): ?>
                <tr>
                    <td><?php echo (int)$p['id']; ?></td>
                    <td><?php echo View::e($p['name']); ?></td>
                    <td><?php echo View::e($p['nation_name']); ?></td>
                    <td><?php echo View::e($p['position']); ?></td>
                    <td><?php echo View::e($p['club']); ?></td>
                    <td><?php echo $p['market_value'] !== null ? number_format((float)$p['market_value'], 0) : '—'; ?></td>
                    <td>
                        <a class="btn btn-sm btn-outline-primary" href="<?php echo View::url('adminPlayer', 'edit', ['id' => $p['id']]); ?>">编辑</a>
                        <a class="btn btn-sm btn-outline-danger" href="<?php echo View::url('adminPlayer', 'delete', ['id' => $p['id']]); ?>" onclick="return confirm('确认删除该球员？')">删除</a>
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
    <div class="d-flex justify-content-center mt-3"><?php echo View::pagination($total, $pageSize, $page, View::url('adminPlayer', 'index')); ?></div>
</div>
