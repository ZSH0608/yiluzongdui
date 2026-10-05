<?php
/**
 * 文件名: index.php
 * 功能  : 资讯列表视图
 * 团队  : 一路纵队
 * 日期  : 2026-10-03
 */
?>
<div class="container">
    <h2 class="page-title">资讯</h2>
    <div class="mb-3">
        <?php $cats = ['', '赛事', '球队', '球星']; foreach ($cats as $c): ?>
            <a class="btn btn-sm <?php echo $category === $c ? 'btn-success' : 'btn-outline-success'; ?> me-1"
               href="<?php echo View::url('news', 'index', $c ? ['category' => $c] : []); ?>"><?php echo $c ?: '全部'; ?></a>
        <?php endforeach; ?>
    </div>
    <?php foreach ($news as $n): ?>
        <div class="card-custom mb-3">
            <h5>
                <a class="text-dark" href="<?php echo View::url('news', 'detail', ['id' => $n['id']]); ?>"><?php echo View::e($n['title']); ?></a>
                <?php if ($n['view_count'] > 500000): ?><span class="badge bg-danger">热</span><?php endif; ?>
            </h5>
            <span class="tag tag-stage"><?php echo View::e($n['category']); ?></span>
            <span class="text-muted small me-2"><?php echo View::e($n['publish_time']); ?></span>
            <span class="text-muted small">浏览 <?php echo number_format((int)$n['view_count']); ?></span>
            <p class="mt-2 mb-0 text-secondary"><?php echo mb_substr(strip_tags($n['content']), 0, 100); ?>…</p>
        </div>
    <?php endforeach; ?>
    <div class="d-flex justify-content-center"><?php echo View::pagination($total, 10, $page, View::url('news', 'index', $category ? ['category' => $category] : [])); ?></div>
</div>
