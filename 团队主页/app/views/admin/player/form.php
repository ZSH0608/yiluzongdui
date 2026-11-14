<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the admin player create/edit form view.
 */

?>
<div class="admin-card">
    <h5 class="mb-3"><?php echo View::e($title); ?></h5>
    <form method="post">
        <div class="row">
            <div class="col-md-6 mb-3"><label class="form-label">姓名</label><input class="form-control" name="name" value="<?php echo View::e($player['name'] ?? ''); ?>" required></div>
            <div class="col-md-6 mb-3">
                <label class="form-label">球队</label>
                <select class="form-select" name="nation_id" required>
                    <?php foreach ($nations as $n): ?>
                        <option value="<?php echo $n['id']; ?>" <?php echo ($player['nation_id'] ?? '') == $n['id'] ? 'selected' : ''; ?>><?php echo View::e($n['name_cn']); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="col-md-4 mb-3"><label class="form-label">球衣号码</label><input class="form-control" name="number" value="<?php echo View::e($player['number'] ?? ''); ?>"></div>
            <div class="col-md-4 mb-3">
                <label class="form-label">位置</label>
                <select class="form-select" name="position">
                    <?php foreach (['门将', '后卫', '中场', '前锋'] as $pos): ?>
                        <option value="<?php echo $pos; ?>" <?php echo ($player['position'] ?? '') === $pos ? 'selected' : ''; ?>><?php echo $pos; ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="col-md-4 mb-3"><label class="form-label">年龄</label><input class="form-control" type="number" name="age" value="<?php echo View::e($player['age'] ?? ''); ?>"></div>
            <div class="col-md-4 mb-3"><label class="form-label">身高(cm)</label><input class="form-control" name="height" value="<?php echo View::e($player['height'] ?? ''); ?>"></div>
            <div class="col-md-4 mb-3"><label class="form-label">俱乐部</label><input class="form-control" name="club" value="<?php echo View::e($player['club'] ?? ''); ?>"></div>
            <div class="col-md-4 mb-3"><label class="form-label">身价(万欧元)</label><input class="form-control" type="number" step="0.01" name="market_value" value="<?php echo View::e($player['market_value'] ?? ''); ?>"></div>
        </div>
        <button class="btn btn-success">保存</button>
        <a class="btn btn-outline-secondary" href="<?php echo View::url('adminPlayer', 'index'); ?>">取消</a>
    </form>
</div>
