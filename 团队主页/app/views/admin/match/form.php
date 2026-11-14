<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the admin match create/edit form view.
 */

$stageOptions = ['小组赛', '32强', '16强', '8强', '半决赛', '季军赛', '决赛'];
?>
<div class="admin-card">
    <h5 class="mb-3"><?php echo View::e($title); ?></h5>
    <form method="post">
        <div class="row">
            <div class="col-md-4 mb-3">
                <label class="form-label">阶段</label>
                <select class="form-select" name="stage">
                    <?php foreach ($stageOptions as $s): ?>
                        <option value="<?php echo $s; ?>" <?php echo ($match['stage'] ?? '小组赛') === $s ? 'selected' : ''; ?>><?php echo $s; ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="col-md-4 mb-3">
                <label class="form-label">小组</label>
                <select class="form-select" name="group_id">
                    <option value="">无</option>
                    <?php foreach ($groups as $g): ?>
                        <option value="<?php echo $g['id']; ?>" <?php echo ($match['group_id'] ?? '') == $g['id'] ? 'selected' : ''; ?>><?php echo View::e($g['group_name']); ?> 组</option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="col-md-4 mb-3">
                <label class="form-label">状态</label>
                <select class="form-select" name="status">
                    <option value="0" <?php echo ($match['status'] ?? 2) == 0 ? 'selected' : ''; ?>>未开赛</option>
                    <option value="1" <?php echo ($match['status'] ?? 2) == 1 ? 'selected' : ''; ?>>进行中</option>
                    <option value="2" <?php echo ($match['status'] ?? 2) == 2 ? 'selected' : ''; ?>>已结束</option>
                </select>
            </div>
            <div class="col-md-6 mb-3">
                <label class="form-label">主队</label>
                <select class="form-select" name="home_nation_id" required>
                    <?php foreach ($nations as $n): ?>
                        <option value="<?php echo $n['id']; ?>" <?php echo ($match['home_nation_id'] ?? '') == $n['id'] ? 'selected' : ''; ?>><?php echo View::e($n['name_cn']); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="col-md-6 mb-3">
                <label class="form-label">客队</label>
                <select class="form-select" name="away_nation_id" required>
                    <?php foreach ($nations as $n): ?>
                        <option value="<?php echo $n['id']; ?>" <?php echo ($match['away_nation_id'] ?? '') == $n['id'] ? 'selected' : ''; ?>><?php echo View::e($n['name_cn']); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="col-md-3 mb-3"><label class="form-label">主队比分</label><input class="form-control" type="number" name="home_score" value="<?php echo View::e($match['home_score'] ?? 0); ?>"></div>
            <div class="col-md-3 mb-3"><label class="form-label">客队比分</label><input class="form-control" type="number" name="away_score" value="<?php echo View::e($match['away_score'] ?? 0); ?>"></div>
            <div class="col-md-6 mb-3"><label class="form-label">比赛时间</label><input class="form-control" type="datetime-local" name="match_time" value="<?php echo View::e($match['match_time'] ?? ''); ?>"></div>
            <div class="col-md-6 mb-3"><label class="form-label">场馆</label><input class="form-control" name="venue" value="<?php echo View::e($match['venue'] ?? ''); ?>"></div>
        </div>
        <button class="btn btn-success">保存</button>
        <a class="btn btn-outline-secondary" href="<?php echo View::url('adminMatch', 'index'); ?>">取消</a>
    </form>
</div>
