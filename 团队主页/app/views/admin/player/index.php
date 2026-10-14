<?php
/**
 * 文件名: index.php
 * 功能  : 后台球员列表视图（中文名 + 搜索 + 多行分页）
 * 团队  : 一路纵队
 * 日期  : 2026-10-03
 */
$q = $q ?? '';
$pagerBase = View::url('adminPlayer', 'index', $q !== '' ? ['q' => $q] : []);
?>
<div class="admin-card">
    <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
        <h5 class="mb-0">球员管理（共 <?php echo (int)$total; ?> 人）</h5>
        <a class="btn btn-success btn-sm" href="<?php echo View::url('adminPlayer', 'add'); ?>">+ 添加球员</a>
    </div>

    <form class="admin-search-bar mb-3" method="get" action="index.php">
        <input type="hidden" name="c" value="adminPlayer">
        <input type="hidden" name="a" value="index">
        <div class="input-group">
            <input type="search" class="form-control" name="q" value="<?php echo View::e($q); ?>" placeholder="按球员中文名 / 英文名 / 球队名搜索" maxlength="40">
            <button class="btn btn-outline-success" type="submit">搜索</button>
            <?php if ($q !== ''): ?>
                <a class="btn btn-outline-secondary" href="<?php echo View::url('adminPlayer', 'index'); ?>">清空</a>
            <?php endif; ?>
        </div>
        <?php if ($q !== ''): ?>
            <div class="form-text mt-1">当前筛选：<?php echo View::e($q); ?>（共 <?php echo (int)$total; ?> 条）</div>
        <?php endif; ?>
    </form>

    <div class="table-responsive">
        <table class="table table-hover table-sm mb-0">
            <thead><tr><th>ID</th><th>姓名</th><th>球队</th><th>位置</th><th>俱乐部</th><th>身价(万欧)</th><th>操作</th></tr></thead>
            <tbody>
            <?php if (!$players): ?>
                <tr><td colspan="7" class="text-center text-muted py-4">没有符合条件的球员</td></tr>
            <?php endif; ?>
            <?php foreach ($players as $p): ?>
                <?php
                    $nameCn = Translate::player($p['name']);
                    $clubCn = Translate::club($p['club'] ?? '');
                ?>
                <tr>
                    <td><?php echo (int)$p['id']; ?></td>
                    <td>
                        <span class="fw-semibold"><?php echo View::e($nameCn); ?></span>
                        <?php if ($nameCn !== $p['name']): ?>
                            <div class="text-muted small"><?php echo View::e($p['name']); ?></div>
                        <?php endif; ?>
                    </td>
                    <td><?php echo View::e($p['nation_name']); ?></td>
                    <td><?php echo View::e($p['position']); ?></td>
                    <td><?php echo View::e($clubCn); ?></td>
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
    <div class="admin-pager mt-3"><?php echo View::pagination($total, $pageSize, $page, $pagerBase); ?></div>
</div>
