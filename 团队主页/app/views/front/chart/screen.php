<?php
/**
 * 文件名: screen.php
 * 功能  : 数据大屏视图（ECharts 动态图表）
 * 团队  : 一路纵队
 * 日期  : 2026-10-03
 */
?>
<div class="container-fluid px-4">
    <h2 class="page-title">📊 世界杯数据大屏</h2>

    <div class="row g-3">
        <div class="col-12 col-lg-6">
            <div class="chart-box"><h5>🏆 球队实力雷达图（FIFA排名/胜率/场均进球/身价）</h5><div id="chartRadar" class="chart"></div></div>
        </div>
        <div class="col-12 col-lg-6">
            <div class="chart-box"><h5>⚽ 射手榜 TOP10</h5><div id="chartGoal" class="chart"></div></div>
        </div>
        <div class="col-12">
            <div class="chart-box"><h5>📈 各小组积分榜（按积分）</h5><div id="chartStanding" class="chart" style="height:520px;"></div></div>
        </div>
        <div class="col-12 col-lg-6">
            <div class="chart-box"><h5>💰 球员身价 TOP15（万欧元）</h5><div id="chartMarket" class="chart"></div></div>
        </div>
        <div class="col-12 col-lg-6">
            <div class="chart-box"><h5>🏢 赞助商行业分布</h5><div id="chartSponsor" class="chart"></div></div>
        </div>
        <div class="col-12 col-lg-6">
            <div class="chart-box"><h5>🔥 球员热度趋势（占位数据）</h5><div id="chartHeat" class="chart"></div></div>
        </div>
        <div class="col-12 col-lg-6">
            <div class="chart-box"><h5>🎲 决赛竞彩赔率（占位数据）</h5><div id="chartOdds" class="chart"></div></div>
        </div>
    </div>
</div>

<script>
document.addEventListener('DOMContentLoaded', function () {
    function render(elId, url, optionFn) {
        fetch(url).then(function (r) { return r.json(); }).then(function (res) {
            if (res.code !== 0) { return; }
            var chart = echarts.init(document.getElementById(elId));
            chart.setOption(optionFn(res.data));
            window.addEventListener('resize', function () { chart.resize(); });
        });
    }

    // 雷达图
    render('chartRadar', 'index.php?c=chart&a=radar', function (d) {
        return { tooltip: {}, legend: { data: d.series.map(function (s) { return s.name; }) },
            radar: { indicator: d.indicator, radius: '65%' },
            series: [{ type: 'radar', data: d.series }] };
    });

    // 射手榜
    render('chartGoal', 'index.php?c=chart&a=goal', function (d) {
        return { tooltip: {}, grid: { left: 90, right: 20 },
            xAxis: { type: 'value' }, yAxis: { type: 'category', data: d.categories },
            series: [{ name: d.series[0].name, type: 'bar', data: d.series[0].data, itemStyle: { color: '#ffc107' }, label: { show: true, position: 'right' } }] };
    });

    // 积分榜（横向条形，滚动）
    render('chartStanding', 'index.php?c=chart&a=standing', function (d) {
        return { tooltip: {}, dataZoom: [{ type: 'slider', yAxisIndex: 0, start: 0, end: 30 }],
            grid: { left: 90, right: 30, top: 10, bottom: 40 },
            xAxis: { type: 'value' }, yAxis: { type: 'category', data: d.categories },
            series: [{ name: d.series[0].name, type: 'bar', data: d.series[0].data, itemStyle: { color: '#0b3d2e' } }] };
    });

    // 身价榜
    render('chartMarket', 'index.php?c=chart&a=market', function (d) {
        return { tooltip: {}, grid: { left: 90, right: 20 },
            xAxis: { type: 'value' }, yAxis: { type: 'category', data: d.categories },
            series: [{ name: d.series[0].name, type: 'bar', data: d.series[0].data, itemStyle: { color: '#28a745' }, label: { show: true, position: 'right' } }] };
    });

    // 赞助商饼图
    render('chartSponsor', 'index.php?c=chart&a=sponsor', function (d) {
        return { tooltip: { trigger: 'item' }, legend: { bottom: 0 },
            series: [{ type: 'pie', radius: ['35%', '65%'], data: d.series, label: { formatter: '{b}: {c}' } }] };
    });

    // 热度趋势
    render('chartHeat', 'index.php?c=chart&a=heat&player=842', function (d) {
        return { tooltip: { trigger: 'axis' }, legend: { data: ['中国热度', '全球热度'] },
            xAxis: { type: 'category', data: d.categories },
            yAxis: { type: 'value', max: 100 },
            series: [{ name: '中国热度', type: 'line', smooth: true, data: d.series[0].data },
                     { name: '全球热度', type: 'line', smooth: true, data: d.series[1].data }] };
    });

    // 赔率柱状
    render('chartOdds', 'index.php?c=chart&a=odds&match=104', function (d) {
        return { tooltip: { trigger: 'axis' }, legend: { data: ['主胜', '平局', '客胜'] },
            xAxis: { type: 'category', data: d.categories },
            yAxis: { type: 'value' },
            series: [{ name: '主胜', type: 'bar', data: d.series[0].data },
                     { name: '平局', type: 'bar', data: d.series[1].data },
                     { name: '客胜', type: 'bar', data: d.series[2].data }] };
    });
});
</script>
