<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the admin team and member management view.
 */

?>
<div class="admin-card mb-3">
    <h5 class="mb-3">团队信息</h5>
    <form method="post" action="<?php echo View::url('adminTeam', 'update'); ?>">
        <div class="row">
            <div class="col-md-4 mb-3"><label class="form-label">队名</label><input class="form-control" name="team_name" value="<?php echo View::e($team['team_name']); ?>" required></div>
            <div class="col-md-4 mb-3"><label class="form-label">口号</label><input class="form-control" name="slogan" value="<?php echo View::e($team['slogan']); ?>"></div>
            <div class="col-md-4 mb-3"><label class="form-label">成立日期</label><input class="form-control" type="date" name="founded_at" value="<?php echo View::e($team['founded_at']); ?>"></div>
            <div class="col-md-12 mb-3"><label class="form-label">团队简介</label><textarea class="form-control" name="description" rows="3"><?php echo View::e($team['description']); ?></textarea></div>
        </div>
        <button class="btn btn-success">保存团队信息</button>
    </form>
</div>

<div class="admin-card">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h5 class="mb-0">团队成员</h5>
        <a class="btn btn-success btn-sm" href="<?php echo View::url('adminTeam', 'memberEdit'); ?>">+ 添加成员</a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover table-sm mb-0">
            <thead><tr><th>姓名</th><th>学号</th><th>职务</th><th>邮箱</th><th>操作</th></tr></thead>
            <tbody>
            <?php foreach ($members as $m): ?>
                <tr>
                    <td><?php echo View::e($m['name']); ?></td>
                    <td><?php echo View::e($m['student_id']); ?></td>
                    <td><?php echo View::e($m['role']); ?></td>
                    <td><?php echo View::e($m['email']); ?></td>
                    <td>
                        <a class="btn btn-sm btn-outline-primary" href="<?php echo View::url('adminTeam', 'memberEdit', ['id' => $m['id']]); ?>">编辑</a>
                        <a class="btn btn-sm btn-outline-danger" href="<?php echo View::url('adminTeam', 'memberDelete', ['id' => $m['id']]); ?>" onclick="return confirm('确认删除？')">删除</a>
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</div>
