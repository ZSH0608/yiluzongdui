<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the admin nation create/edit form view.
 */

?>
<div class="admin-card">
    <h5 class="mb-3"><?php echo View::e($title); ?></h5>
    <form method="post">
        <div class="row">
            <div class="col-md-6 mb-3"><label class="form-label">中文名</label><input class="form-control" name="name_cn" value="<?php echo View::e($nation['name_cn'] ?? ''); ?>" required></div>
            <div class="col-md-6 mb-3"><label class="form-label">英文名</label><input class="form-control" name="name_en" value="<?php echo View::e($nation['name_en'] ?? ''); ?>" required></div>
            <div class="col-md-4 mb-3">
                <label class="form-label">小组</label>
                <select class="form-select" name="group_id">
                    <option value="">无</option>
                    <?php foreach ($groups as $g): ?>
                        <option value="<?php echo $g['id']; ?>" <?php echo ($nation['group_id'] ?? '') == $g['id'] ? 'selected' : ''; ?>><?php echo View::e($g['group_name']); ?> 组</option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="col-md-4 mb-3"><label class="form-label">大洲</label><input class="form-control" name="confederation" value="<?php echo View::e($nation['confederation'] ?? ''); ?>"></div>
            <div class="col-md-4 mb-3"><label class="form-label">FIFA 排名</label><input class="form-control" type="number" name="fifa_rank" value="<?php echo View::e($nation['fifa_rank'] ?? ''); ?>"></div>
            <div class="col-md-6 mb-3"><label class="form-label">主教练</label><input class="form-control" name="coach" value="<?php echo View::e($nation['coach'] ?? ''); ?>"></div>
        </div>
        <button class="btn btn-success">保存</button>
        <a class="btn btn-outline-secondary" href="<?php echo View::url('adminNation', 'index'); ?>">取消</a>
    </form>
</div>
