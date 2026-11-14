<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the admin resource create/edit form view.
 */

?>
<div class="admin-card">
    <h5 class="mb-3"><?php echo View::e($title); ?></h5>
    <form method="post">
        <div class="row">
            <div class="col-md-6 mb-3"><label class="form-label">标题</label><input class="form-control" name="title" value="<?php echo View::e($resource['title'] ?? ''); ?>" required></div>
            <div class="col-md-3 mb-3">
                <label class="form-label">类型</label>
                <select class="form-select" name="type">
                    <option value="1" <?php echo ($resource['type'] ?? 1) == 1 ? 'selected' : ''; ?>>团队作业</option>
                    <option value="2" <?php echo ($resource['type'] ?? 1) == 2 ? 'selected' : ''; ?>>个人作业</option>
                </select>
            </div>
            <div class="col-md-3 mb-3"><label class="form-label">提交人</label><input class="form-control" name="owner" value="<?php echo View::e($resource['owner'] ?? ''); ?>"></div>
            <div class="col-md-12 mb-3"><label class="form-label">文件路径</label><input class="form-control" name="file_path" value="<?php echo View::e($resource['file_path'] ?? ''); ?>" placeholder="/data/team/xxx.pdf"></div>
        </div>
        <button class="btn btn-success">保存</button>
        <a class="btn btn-outline-secondary" href="<?php echo View::url('adminResource', 'index'); ?>">取消</a>
    </form>
</div>
