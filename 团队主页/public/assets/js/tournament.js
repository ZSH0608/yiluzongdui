/* 文件名: tournament.js；功能: 对阵图滚动、键盘导航及打印；团队: 一路纵队；日期: 2026-10-14 */
document.querySelectorAll('.tournament-panel').forEach(function (panel) {
    var area = panel.querySelector('.tournament-scroll');
    var print = panel.querySelector('.tournament-print');
    if (print) print.addEventListener('click', function () { window.print(); });
    if (!area) return;
    var buttons = panel.querySelectorAll('[data-bracket-scroll]');
    function refresh() {
        buttons.forEach(function (button) {
            button.disabled = button.dataset.bracketScroll === 'start'
                ? area.scrollLeft <= 1 : area.scrollLeft >= area.scrollWidth - area.clientWidth - 1;
        });
    }
    buttons.forEach(function (button) {
        button.addEventListener('click', function () {
            area.scrollTo({ left: button.dataset.bracketScroll === 'start' ? 0 : area.scrollWidth,
                behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth' });
        });
    });
    area.addEventListener('keydown', function (event) {
        if (event.key === 'Home' || event.key === 'End') {
            event.preventDefault();
            area.scrollLeft = event.key === 'Home' ? 0 : area.scrollWidth;
        }
    });
    area.addEventListener('scroll', refresh, { passive: true });
    window.addEventListener('resize', refresh);
    area.scrollLeft = (area.scrollWidth - area.clientWidth) / 2;
    refresh();
});
