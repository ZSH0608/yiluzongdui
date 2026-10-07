<?php
/**
 * 文件名: index.php
 * 功能  : 前台首页视图（视频 Hero + 数据概览 + 团队 + 资讯）
 * 团队  : 一路纵队
 * 日期  : 2026-10-04
 */
?>
<div class="container-fluid px-0">
    <section class="hero-video-wrap">
        <?php if (is_file(APP_ROOT . '/public/assets/uploads/videos/hero.mp4')): ?>
        <video autoplay muted loop playsinline preload="metadata" poster="<?php echo View::asset('images/football-hero.svg'); ?>" class="hero-video-bg" aria-hidden="true">
            <source src="<?php echo View::asset('uploads/videos/hero.mp4'); ?>" type="video/mp4">
        </video>
        <?php endif; ?>
        <div class="hero-video-overlay">
            <div class="hero-eyebrow">一路纵队 · 世界杯数据与故事</div>
            <h1><?php echo View::e($team['team_name']); ?></h1>
            <div class="slogan"><?php echo View::e($team['slogan']); ?></div>
            <a class="btn btn-warning btn-lg fw-bold" href="<?php echo View::url('chart', 'screen'); ?>">📊 进入数据大屏</a>
        </div>
    </section>
</div>

<div class="container">
    <div class="row g-3 mb-4">
        <div class="col-6 col-md-3"><div class="stat-card"><div class="num"><?php echo $stats['nations']; ?></div><div class="label">参赛球队</div></div></div>
        <div class="col-6 col-md-3"><div class="stat-card"><div class="num"><?php echo $stats['players']; ?></div><div class="label">参赛球员</div></div></div>
        <div class="col-6 col-md-3"><div class="stat-card"><div class="num"><?php echo $stats['matches']; ?></div><div class="label">比赛场次</div></div></div>
        <div class="col-6 col-md-3"><div class="stat-card"><div class="num"><?php echo $stats['goals']; ?></div><div class="label">总进球数</div></div></div>
    </div>

    <h3 class="section-title">👥 团队成员</h3>
    <div class="row row-cols-2 row-cols-md-3 row-cols-lg-5 g-3 mb-4">
        <?php foreach ($members as $m): ?>
            <div class="col">
                <div class="card-custom text-center">
                    <div class="avatar-circle"><?php echo mb_substr(View::e($m['name']), 0, 1); ?></div>
                    <div class="fw-bold"><?php echo View::e($m['name']); ?></div>
                    <div class="text-muted small"><?php echo View::e($m['role']); ?></div>
                    <a class="small" href="<?php echo View::url('team', 'detail', ['id' => $m['id']]); ?>">查看详情</a>
                </div>
            </div>
        <?php endforeach; ?>
    </div>

    <h3 class="section-title">📰 热门资讯</h3>
    <div class="row g-3">
        <?php foreach ($news as $n): ?>
            <div class="col-md-6">
                <div class="card-custom">
                    <div class="d-flex justify-content-between align-items-start mb-2">
                        <a class="fw-bold h6 text-dark" href="<?php echo View::url('news', 'detail', ['id' => $n['id']]); ?>"><?php echo View::e($n['title']); ?></a>
                        <span class="tag tag-stage"><?php echo View::e($n['category']); ?></span>
                    </div>
                    <p class="text-muted small mb-1"><?php echo View::e($n['publish_time']); ?> · 浏览 <?php echo number_format((int)$n['view_count']); ?></p>
                    <p class="mb-0 text-secondary"><?php echo mb_substr(strip_tags($n['content']), 0, 60); ?>…</p>
                </div>
            </div>
        <?php endforeach; ?>
    </div>
</div>
