<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the admin news create/edit form view.
 */

?>
<div class="admin-card">
    <h5 class="mb-3"><?php echo View::e($title); ?></h5>
    <form method="post">
        <div class="mb-3"><label class="form-label">标题</label><input class="form-control" name="title" value="<?php echo View::e($news['title'] ?? ''); ?>" required></div>
        <div class="row">
            <div class="col-md-4 mb-3">
                <label class="form-label">分类</label>
                <select class="form-select" name="category">
                    <?php foreach (['赛事', '球队', '球星'] as $c): ?>
                        <option value="<?php echo $c; ?>" <?php echo ($news['category'] ?? '赛事') === $c ? 'selected' : ''; ?>><?php echo $c; ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="col-md-4 mb-3">
                <label class="form-label">状态</label>
                <select class="form-select" name="status">
                    <option value="1" <?php echo ($news['status'] ?? 1) == 1 ? 'selected' : ''; ?>>发布</option>
                    <option value="0" <?php echo ($news['status'] ?? 1) == 0 ? 'selected' : ''; ?>>草稿</option>
                </select>
            </div>
            <div class="col-md-4 mb-3"><label class="form-label">发布时间</label><input class="form-control" type="datetime-local" name="publish_time" value="<?php echo View::e($news['publish_time'] ?? ''); ?>"></div>
        </div>
        <div class="mb-3"><label class="form-label">正文</label><textarea class="form-control" name="content" rows="10" required><?php echo View::e($news['content'] ?? ''); ?></textarea></div>
        <button class="btn btn-success">保存</button>
        <a class="btn btn-outline-secondary" href="<?php echo View::url('adminNews', 'index'); ?>">取消</a>
    </form>
</div>
