<?php
/**
 * 文件名: index.php
 * 功能  : 前台首页视图示例（MVC 的 V 层）
 * 团队  : 一路纵队
 * 日期  : 2026-09-25
 * 版本  : v1.0
 */
?>
<section class="hero">
    <h2><?php echo isset($welcome) ? View::e($welcome) : '欢迎'; ?></h2>
    <p>这是一个 PHP + MySQL + MVC 空白框架，团队成员可在此基础开发。</p>
</section>
