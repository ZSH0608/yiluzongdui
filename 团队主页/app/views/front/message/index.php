<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）、何熹淳（2410721）
 * This is the frontend guestbook page view.
 */

?>
<div class="container">
    <h2 class="page-title">留言板</h2>
    <?php if ($submitted): ?>
        <div class="alert alert-success">留言已提交，审核通过后显示，感谢参与！</div>
    <?php endif; ?>

    <div class="card-custom mb-4">
        <h5>我要留言</h5>
        <form method="post" action="<?php echo View::url('message', 'submit'); ?>">
            <div class="row">
                <div class="col-md-6 mb-2"><input class="form-control" name="nickname" placeholder="昵称（可留空）"></div>
                <div class="col-md-6 mb-2"><input class="form-control" name="email" type="email" placeholder="邮箱（可留空）"></div>
            </div>
            <textarea class="form-control mb-2" name="content" rows="3" required placeholder="说点什么…（提交后需管理员审核）"></textarea>
            <button class="btn btn-success">提交留言</button>
        </form>
    </div>

    <?php foreach ($messages as $m): ?>
        <div class="message-item">
            <div class="d-flex justify-content-between">
                <strong><?php echo View::e($m['nickname']); ?></strong>
                <span class="text-muted small"><?php echo View::e($m['created_at']); ?></span>
            </div>
            <p class="mt-2 mb-0"><?php echo nl2br(View::e($m['content'])); ?></p>
            <?php if ($m['reply']): ?>
                <div class="reply-box"><strong>管理员回复：</strong><?php echo nl2br(View::e($m['reply'])); ?></div>
            <?php endif; ?>
        </div>
    <?php endforeach; ?>

    <div class="d-flex justify-content-center"><?php echo View::pagination($total, 10, $page, View::url('message', 'index')); ?></div>
</div>
