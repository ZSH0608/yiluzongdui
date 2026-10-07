/* 何熹淳 2410721：数据库筛选 + 可审计分母 + 无数据/失败状态。 */
document.addEventListener('DOMContentLoaded', function () {
    'use strict';
    var form = document.getElementById('analysisFilters');
    if (!form) { return; }
    var stage = document.getElementById('analysisStage');
    var group = document.getElementById('analysisGroup');
    var status = document.getElementById('analysisStatus');
    var shootingEl = document.getElementById('chartShooting');
    var timingEl = document.getElementById('chartGoalTiming');
    var shootingChart, timingChart, pending;
    function clearCharts(message) {
        if (shootingChart) { shootingChart.dispose(); shootingChart = null; }
        if (timingChart) { timingChart.dispose(); timingChart = null; }
        shootingEl.textContent = message;
        timingEl.textContent = message;
        ['shootingRows', 'timingRows', 'analysisSource'].forEach(function (id) { document.getElementById(id).textContent = ''; });
    }
    function row(parent, values) {
        var tr = document.createElement('tr');
        values.forEach(function (value) { var td = document.createElement('td'); td.textContent = value; tr.appendChild(td); });
        parent.appendChild(tr);
    }
    function draw(data) {
        clearCharts('暂无可用记录');
        var summary = '已结束 ' + data.matches + ' 场 · 射门统计匹配 ' + data.matched + '/' + data.matches + ' 场 · 进球记录 ' + data.event_goals + ' 条';
        if (data.matched < data.matches) { summary += '。部分射门记录缺失或与比赛信息不一致，未纳入射正率。'; }
        if (data.event_goals !== data.score_goals) { summary += '。进球记录与比分合计（' + data.score_goals + '）不一致，请核对数据。'; }
        if (data.unknown_minutes) { summary += '。另有 ' + data.unknown_minutes + ' 条分钟不明。'; }
        status.textContent = summary;
        document.getElementById('analysisSource').textContent = data.source.label + '；版本 ' + data.source.revision.slice(0, 12)
            + '。射门快照按比赛日期、主客队和比分核对后使用；时段来自当前数据库 goal 表。';
        data.teams.forEach(function (t) { row(document.getElementById('shootingRows'), [t.name, t.played + '/' + t.expected, t.played ? t.on_target : '—', t.played ? t.shots : '—', t.rate === null ? '—' : t.rate.toFixed(1) + '%']); });
        data.bins.forEach(function (b) { row(document.getElementById('timingRows'), [b.name, b.value]); });
        row(document.getElementById('timingRows'), ['分钟不明', data.unknown_minutes]);
        var top = data.teams.filter(function (t) { return t.rate !== null; }).slice(0, 10);
        var narrow = window.innerWidth < 600;
        if (top.length) {
            shootingEl.textContent = '';
            shootingChart = echarts.init(shootingEl);
            shootingChart.setOption({color: ['#256a56'], animation: false,
                grid: {left: 12, right: 46, top: 20, bottom: 26, containLabel: true},
                tooltip: {trigger: 'item', renderMode: 'richText', confine: true, formatter: function (p) {
                    var t = top[p.dataIndex]; return t.name + '\n射正率：' + t.rate.toFixed(1) + '%\n射正／射门：' + t.on_target + '／' + t.shots + ' 次\n覆盖／已赛：' + t.played + '／' + t.expected + ' 场';
                }},
                xAxis: {type: 'value', min: 0, max: 100, interval: 25, axisLabel: {formatter: '{value}%'}},
                yAxis: {type: 'category', inverse: true, data: top.map(function (t) { return t.name; }), axisLabel: {width: narrow ? 68 : 92, overflow: 'truncate'}},
                series: [{type: 'bar', barMaxWidth: 22, data: top.map(function (t) { return t.rate; }), label: {show: true, position: 'right', formatter: '{c}%'}}]
            });
        }
        if (data.matches && data.event_goals > data.unknown_minutes) {
            timingEl.textContent = '';
            timingChart = echarts.init(timingEl);
            timingChart.setOption({color: ['#487caf'], animation: false,
                grid: {left: 18, right: 20, top: 32, bottom: 24, containLabel: true},
                tooltip: {trigger: 'axis', renderMode: 'richText', confine: true},
                xAxis: {type: 'category', data: data.bins.map(function (b) { return b.name; }), axisLabel: {interval: 0, rotate: narrow ? 50 : 30}},
                yAxis: {type: 'value', name: '进球数（球）', min: 0, minInterval: 1},
                series: [{name: '进球记录', type: 'bar', barMaxWidth: 36, data: data.bins.map(function (b) { return b.value; }), label: {show: true, position: 'top'}}]
            });
        } else if (data.matches && !data.event_goals) { timingEl.textContent = '当前范围无进球记录（不一定表示比分为零）'; }
    }
    function load() {
        if (pending) { pending.abort(); }
        pending = new AbortController();
        var request = pending;
        status.textContent = '正在读取所选范围…';
        clearCharts('加载中…');
        var params = new URLSearchParams({c: 'chart', a: 'analysis', stage: stage.value, group: group.value});
        fetch('index.php?' + params.toString(), {signal: request.signal}).then(function (response) {
            if (!response.ok) { throw new Error('HTTP'); } return response.json();
        }).then(function (response) {
            if (request !== pending) { return; }
            if (response.code !== 0) { throw new Error('API'); } draw(response.data);
        }).catch(function (error) {
            if (error.name === 'AbortError' || request !== pending) { return; }
            clearCharts('数据暂不可用'); status.textContent = '读取失败，请点击“刷新数据”重试。';
        });
    }
    form.addEventListener('submit', function (e) { e.preventDefault(); load(); });
    stage.addEventListener('change', function () { if (stage.value && stage.value !== '小组赛') { group.value = '0'; } load(); });
    group.addEventListener('change', function () { if (group.value !== '0') { stage.value = '小组赛'; } load(); });
    window.addEventListener('resize', function () { if (shootingChart) { shootingChart.resize(); } if (timingChart) { timingChart.resize(); } });
    load();
});
