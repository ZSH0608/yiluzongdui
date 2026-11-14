<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the news list page view.
 */

?>
<div class="news-page">
    <section class="news-hero">
        <img class="news-hero-player" src="<?php echo View::asset('images/news-hero-yamal.jpg'); ?>" alt="西班牙球员拉明·亚马尔在比赛中与法国队员拼抢" fetchpriority="high">
        <img class="news-hero-trophy" src="<?php echo View::asset('images/news-hero-trophy.svg'); ?>" alt="金色世界杯奖杯插画">
        <div class="container news-hero-content">
            <p class="news-eyebrow">一路纵队 · 世界杯现场</p>
            <h1>绿茵快讯</h1>
            <p class="news-hero-copy">跟上每一次精彩瞬间，发现赛场内外的新鲜故事。</p>
            <span class="news-hero-rule" aria-hidden="true"></span>
        </div>
        <span class="news-hero-credit">
            Photo: <a href="https://commons.wikimedia.org/wiki/File:Lamine_Yamal_Lucas_Digne_France_v_Spain_7.24.26-157.jpg" target="_blank" rel="noopener noreferrer">Bryan Berlin / WikiPortraits</a>
            · <a href="https://creativecommons.org/licenses/by-sa/4.0/" target="_blank" rel="noopener noreferrer">CC BY-SA 4.0</a>
        </span>
    </section>
    <div class="container news-content">
        <div class="news-toolbar">
            <div>
                <h2 class="page-title mb-1">最新资讯</h2>
                <p class="news-toolbar-note mb-0">赛事、球队与球星动态，一站尽览</p>
            </div>
            <div class="news-filters" aria-label="资讯分类">
        <?php $cats = ['', '赛事', '球队', '球星']; foreach ($cats as $c): ?>
            <a class="btn btn-sm <?php echo $category === $c ? 'btn-success' : 'btn-outline-success'; ?> me-1"
               href="<?php echo View::url('news', 'index', $c ? ['category' => $c] : []); ?>"><?php echo $c ?: '全部'; ?></a>
        <?php endforeach; ?>
        </div>
        </div>
        <div class="news-grid">
            <?php foreach ($news as $n): ?>
                <?php
                    $visual = $n['visual'];
                    $categoryIcon = $visual['type'] === '球队' ? '🏳️' : ($visual['type'] === '球星' ? '⭐' : '🏆');
                ?>
                <article class="news-card">
                    <div class="news-play-animation" aria-hidden="true">
                        <span class="news-flying-ball">⚽</span>
                    </div>
                    <div class="news-card-heading">
                        <span class="news-category-icon" aria-hidden="true">
                            <?php if ($visual['image'] !== ''): ?>
                                <img src="<?php echo View::e($visual['image']); ?>" alt="<?php echo View::e($visual['alt']); ?>" loading="lazy">
                            <?php else: ?>
                                <?php echo $categoryIcon; ?>
                            <?php endif; ?>
                        </span>
                        <span class="news-category-label"><?php echo View::e($n['category']); ?></span>
                        <?php if ($n['view_count'] > 500000): ?><span class="badge bg-danger ms-auto">热门</span><?php endif; ?>
                    </div>
                    <h3 class="news-card-title">
                        <a href="<?php echo View::url('news', 'detail', ['id' => $n['id']]); ?>"><?php echo View::e($n['title']); ?></a>
                    </h3>
                    <p class="news-card-summary"><?php echo View::e(mb_substr(strip_tags($n['content']), 0, 100)); ?>…</p>
                    <div class="news-card-footer">
                        <time datetime="<?php echo View::e($n['publish_time']); ?>"><?php echo View::e(date('Y.m.d', strtotime($n['publish_time']))); ?></time>
                        <span>浏览 <?php echo number_format((int)$n['view_count']); ?></span>
                        <a href="<?php echo View::url('news', 'detail', ['id' => $n['id']]); ?>" aria-label="阅读：<?php echo View::e($n['title']); ?>">阅读全文 <span aria-hidden="true">→</span></a>
                    </div>
                </article>
            <?php endforeach; ?>
        </div>
        <?php if (!$news): ?>
            <div class="news-empty">暂时没有这类资讯，换个分类看看吧。</div>
        <?php endif; ?>
        <div class="d-flex justify-content-center news-pagination"><?php echo View::pagination($total, 10, $page, View::url('news', 'index', $category ? ['category' => $category] : [])); ?></div>
    </div>
</div>
