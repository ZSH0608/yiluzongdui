<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the admin member create/edit form view.
 */

?>
<div class="admin-card">
    <h5 class="mb-3"><?php echo View::e($title); ?></h5>
    <form method="post" action="<?php echo View::url('adminTeam', 'memberSave'); ?>">
        <input type="hidden" name="id" value="<?php echo $member['id'] ?? 0; ?>">
        <div class="row">
            <div class="col-md-4 mb-3"><label class="form-label">姓名</label><input class="form-control" name="name" value="<?php echo View::e($member['name'] ?? ''); ?>" required></div>
            <div class="col-md-4 mb-3"><label class="form-label">学号</label><input class="form-control" name="student_id" value="<?php echo View::e($member['student_id'] ?? ''); ?>"></div>
            <div class="col-md-4 mb-3"><label class="form-label">职务</label><input class="form-control" name="role" value="<?php echo View::e($member['role'] ?? '队员'); ?>"></div>
            <div class="col-md-4 mb-3"><label class="form-label">邮箱</label><input class="form-control" name="email" value="<?php echo View::e($member['email'] ?? ''); ?>"></div>
            <div class="col-md-4 mb-3"><label class="form-label">个人主页/GitHub</label><input class="form-control" name="github" value="<?php echo View::e($member['github'] ?? ''); ?>"></div>
            <div class="col-md-4 mb-3"><label class="form-label">排序</label><input class="form-control" type="number" name="order_no" value="<?php echo View::e($member['order_no'] ?? 0); ?>"></div>
            <div class="col-md-12 mb-3"><label class="form-label">个人简介</label><textarea class="form-control" name="intro" rows="3"><?php echo View::e($member['intro'] ?? ''); ?></textarea></div>
        </div>
        <button class="btn btn-success">保存</button>
        <a class="btn btn-outline-secondary" href="<?php echo View::url('adminTeam', 'index'); ?>">取消</a>
    </form>
</div>
