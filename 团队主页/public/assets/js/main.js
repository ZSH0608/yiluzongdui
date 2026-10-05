/* ============================================================
   文件名 : main.js
   功能   : 前台公共脚本（导航高亮）
   团队   : 一路纵队
   日期   : 2026-10-03
   ============================================================ */

document.addEventListener('DOMContentLoaded', function () {
    // 导航高亮：根据当前 c/a 参数匹配对应链接
    var params = new URLSearchParams(window.location.search);
    var currentC = params.get('c') || 'home';
    var links = document.querySelectorAll('.site-navbar .nav-link');
    links.forEach(function (link) {
        var href = link.getAttribute('href');
        var hrefParams = new URLSearchParams((href || '').split('?')[1] || '');
        var linkC = hrefParams.get('c') || 'home';
        if (linkC === currentC) {
            link.classList.add('active');
        }
    });
});
