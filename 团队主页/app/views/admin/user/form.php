<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the admin user create/edit form view.
 */

?>
<div class="admin-card">
    <h5 class="mb-3"><?php echo View::e($title); ?></h5>
    <form method="post">
        <div class="row">
            <div class="col-md-4 mb-3"><label class="form-label">用户名</label><input class="form-control" name="username" value="<?php echo View::e($admin['username'] ?? ''); ?>" required></div>
            <div class="col-md-4 mb-3"><label class="form-label">真实姓名</label><input class="form-control" name="real_name" value="<?php echo View::e($admin['real_name'] ?? ''); ?>"></div>
            <div class="col-md-4 mb-3"><label class="form-label">密码<?php echo $admin ? '（留空不修改）' : ''; ?></label><input class="form-control" type="password" name="password" <?php echo $admin ? '' : 'required'; ?>></div>
            <div class="col-md-4 mb-3">
                <label class="form-label">角色</label>
                <select class="form-select" name="role">
                    <option value="1" <?php echo ($admin['role'] ?? 1) == 1 ? 'selected' : ''; ?>>超级管理员</option>
                    <option value="2" <?php echo ($admin['role'] ?? 1) == 2 ? 'selected' : ''; ?>>编辑</option>
                </select>
            </div>
            <div class="col-md-4 mb-3">
                <label class="form-label">状态</label>
                <select class="form-select" name="status">
                    <option value="1" <?php echo ($admin['status'] ?? 1) == 1 ? 'selected' : ''; ?>>启用</option>
                    <option value="0" <?php echo ($admin['status'] ?? 1) == 0 ? 'selected' : ''; ?>>禁用</option>
                </select>
            </div>
        </div>
        <button class="btn btn-success">保存</button>
        <a class="btn btn-outline-secondary" href="<?php echo View::url('adminUser', 'index'); ?>">取消</a>
    </form>
</div>
