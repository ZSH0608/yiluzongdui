<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the admin login form view.
 */

?>
<div class="login-card">
    <h2>一路纵队 · 后台登录</h2>
    <?php if ($error): ?><div class="alert alert-danger"><?php echo View::e($error); ?></div><?php endif; ?>
    <form method="post" action="<?php echo View::url('admin', 'login'); ?>">
        <div class="mb-3"><input class="form-control" name="username" placeholder="用户名" required autofocus></div>
        <div class="mb-3"><input class="form-control" name="password" type="password" placeholder="密码" required></div>
        <button class="btn btn-success w-100">登 录</button>
    </form>
    <div class="text-center mt-3"><a class="small text-muted" href="index.php">← 返回前台</a></div>
</div>
