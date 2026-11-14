<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the news detail page view with comments.
 */

?>
<div class="container">
    <h2 class="page-title"><?php echo View::e($news['title']); ?></h2>
    <div class="text-muted small mb-3">
        分类：<?php echo View::e($news['category']); ?> ·
        发布时间：<?php echo View::e($news['publish_time']); ?> ·
        浏览 <?php echo (int)$news['view_count']; ?>
    </div>
    <div class="card-custom mb-4"><p class="mb-0" style="line-height:2;"><?php echo nl2br(View::e($news['content'])); ?></p></div>

    <h5 class="section-title">评论（<?php echo count($comments); ?>）</h5>
    <?php foreach ($comments as $c): ?>
        <div class="message-item">
            <div class="d-flex justify-content-between"><strong><?php echo View::e($c['user_name']); ?></strong><span class="text-muted small"><?php echo View::e($c['created_at']); ?></span></div>
            <p class="mb-0 mt-1"><?php echo View::e($c['content']); ?></p>
        </div>
    <?php endforeach; ?>
    <a class="btn btn-outline-secondary" href="<?php echo View::url('news', 'index'); ?>">← 返回资讯列表</a>
</div>
