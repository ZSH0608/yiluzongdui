<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）、何熹淳（2410721）
 * This is the data dashboard page (market/radar/standing by Zhang; shooting analysis by He; shared shell).
 */

?>
<div class="container-fluid px-4">
    <h2 class="page-title">📊 世界杯数据大屏</h2>
    <?php include __DIR__ . '/analysis.php'; ?>
    <h3 class="section-title">更多赛事视角</h3>

    <div class="row g-3">
        <div class="col-12">
            <div class="chart-box">
                <div class="chart-box-head">
                    <h5 class="mb-0">🏆 球队指标雷达图</h5>
                    <div class="chart-actions">
                        <button type="button" class="btn btn-sm btn-success" id="btnAddNation">添加球队</button>
                        <button type="button" class="btn btn-sm btn-outline-secondary" id="btnClearRadar">清空</button>
                    </div>
                </div>
                <div id="radarTags" class="picker-tags"></div>
                <div id="chartRadar" class="chart"></div>
            </div>
        </div>
        <div class="col-12">
            <div class="chart-box">
                <div class="chart-box-head">
                    <h5 class="mb-0">💰 球员身价倒序榜（万欧元）</h5>
                    <div class="chart-actions">
                        <button type="button" class="btn btn-sm btn-success" id="btnAddPlayer">添加球员</button>
                        <button type="button" class="btn btn-sm btn-outline-secondary" id="btnResetMarket">恢复默认 TOP10</button>
                    </div>
                </div>
                <div id="marketTags" class="picker-tags"></div>
                <div id="chartMarket" class="chart" style="height:420px;"></div>
            </div>
        </div>
        <div class="col-12">
            <div class="chart-box"><h5>📈 各小组积分榜（按积分）</h5><div id="chartStanding" class="chart" style="height:520px;"></div></div>
        </div>
        <div class="col-12 col-lg-6">
            <div class="chart-box"><h5>🏢 赞助商行业分布（占位）</h5><div id="chartSponsor" class="chart"></div></div>
        </div>
        <div class="col-12 col-lg-6">
            <div class="chart-box"><h5>🔥 球员热度趋势（占位数据）</h5><div id="chartHeat" class="chart"></div></div>
        </div>
        <div class="col-12 col-lg-6">
            <div class="chart-box"><h5>🎲 决赛竞彩赔率（占位数据）</h5><div id="chartOdds" class="chart"></div></div>
        </div>
    </div>
</div>

<!-- 添加球员 -->
<div class="modal fade" id="playerPickerModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-scrollable">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">选择球员加入身价榜</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="关闭"></button>
            </div>
            <div class="modal-body">
                <input type="search" class="form-control mb-3" id="playerSearch" placeholder="搜索中文名 / 英文名 / 球队">
                <div id="playerPickerList" class="picker-list"></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">取消</button>
                <button type="button" class="btn btn-success" id="btnConfirmPlayers">加入榜单</button>
            </div>
        </div>
    </div>
</div>

<!-- 添加球队 -->
<div class="modal fade" id="nationPickerModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-scrollable">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">选择球队加入雷达图</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="关闭"></button>
            </div>
            <div class="modal-body">
                <input type="search" class="form-control mb-3" id="nationSearch" placeholder="搜索中文队名">
                <div id="nationPickerList" class="picker-list"></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">取消</button>
                <button type="button" class="btn btn-success" id="btnConfirmNations">加入对比</button>
            </div>
        </div>
    </div>
</div>

<script>
document.addEventListener('DOMContentLoaded', function () {
    function render(elId, url, optionFn) {
        var el = document.getElementById(elId);
        el.textContent = '正在读取数据…';
        fetch(url).then(function (r) { if (!r.ok) { throw new Error('HTTP'); } return r.json(); }).then(function (res) {
            if (res.code !== 0) { throw new Error('API'); }
            if (!res.data || !res.data.series || !res.data.series.length) { el.textContent = '暂无数据'; return; }
            el.textContent = '';
            var chart = echarts.init(el);
            chart.setOption(optionFn(res.data));
            window.addEventListener('resize', function () { chart.resize(); });
        }).catch(function () { el.textContent = '数据暂不可用，请刷新重试'; });
    }

    // ---------- 雷达图（默认空） ----------
    var radarIds = [];
    var radarNames = {};
    var radarChart = null;
    var radarEl = document.getElementById('chartRadar');

    function renderRadarTags() {
        var box = document.getElementById('radarTags');
        if (!radarIds.length) {
            box.innerHTML = '<span class="text-muted small">尚未添加球队</span>';
            return;
        }
        box.innerHTML = radarIds.map(function (id) {
            return '<span class="picker-tag">' + (radarNames[id] || id) +
                ' <button type="button" data-id="' + id + '" aria-label="移除">&times;</button></span>';
        }).join('');
        box.querySelectorAll('button').forEach(function (btn) {
            btn.addEventListener('click', function () {
                var id = parseInt(btn.getAttribute('data-id'), 10);
                radarIds = radarIds.filter(function (x) { return x !== id; });
                delete radarNames[id];
                loadRadar();
            });
        });
    }

    function loadRadar() {
        renderRadarTags();
        if (!radarIds.length) {
            if (radarChart) { radarChart.dispose(); radarChart = null; }
            radarEl.textContent = '请点击「添加球队」选择对比对象';
            return;
        }
        radarEl.textContent = '正在读取数据…';
        fetch('index.php?c=chart&a=radar&ids=' + radarIds.join(',')).then(function (r) {
            if (!r.ok) { throw new Error('HTTP'); }
            return r.json();
        }).then(function (res) {
            if (res.code !== 0) { throw new Error('API'); }
            var d = res.data;
            if (!d.series || !d.series.length) {
                radarEl.textContent = '暂无数据';
                return;
            }
            radarEl.textContent = '';
            if (radarChart) { radarChart.dispose(); }
            radarChart = echarts.init(radarEl);
            radarChart.setOption({
                tooltip: {},
                legend: { data: d.series.map(function (s) { return s.name; }), bottom: 0 },
                radar: { indicator: d.indicator, radius: '58%' },
                series: [{ type: 'radar', data: d.series }]
            });
            window.addEventListener('resize', function () { if (radarChart) radarChart.resize(); });
        }).catch(function () { radarEl.textContent = '数据暂不可用，请刷新重试'; });
    }

    document.getElementById('btnClearRadar').addEventListener('click', function () {
        radarIds = [];
        radarNames = {};
        loadRadar();
    });

    // ---------- 身价榜 ----------
    var marketIds = []; // 空 = 使用默认 TOP10；有值 = 自定义集合
    var marketNames = {};
    var marketUseCustom = false;
    var marketChart = null;
    var marketEl = document.getElementById('chartMarket');

    function renderMarketTags() {
        var box = document.getElementById('marketTags');
        if (!marketUseCustom || !marketIds.length) {
            box.innerHTML = '<span class="text-muted small">当前：默认身价 TOP10；可通过「添加球员」扩充榜单</span>';
            return;
        }
        box.innerHTML = marketIds.map(function (id) {
            return '<span class="picker-tag">' + (marketNames[id] || ('#' + id)) +
                ' <button type="button" data-id="' + id + '" aria-label="移除">&times;</button></span>';
        }).join('');
        box.querySelectorAll('button').forEach(function (btn) {
            btn.addEventListener('click', function () {
                var id = parseInt(btn.getAttribute('data-id'), 10);
                marketIds = marketIds.filter(function (x) { return x !== id; });
                delete marketNames[id];
                if (!marketIds.length) {
                    marketUseCustom = false;
                }
                loadMarket();
            });
        });
    }

    function loadMarket() {
        renderMarketTags();
        marketEl.textContent = '正在读取数据…';
        var url = 'index.php?c=chart&a=market';
        if (marketUseCustom && marketIds.length) {
            url += '&ids=' + marketIds.join(',');
        }
        fetch(url).then(function (r) {
            if (!r.ok) { throw new Error('HTTP'); }
            return r.json();
        }).then(function (res) {
            if (res.code !== 0) { throw new Error('API'); }
            var d = res.data;
            if (!d.items || !d.items.length) {
                marketEl.textContent = '暂无数据';
                return;
            }
            // 同步当前榜单（按身价从高到低）
            var ordered = d.items.slice().reverse();
            marketIds = ordered.map(function (item) { return item.id; });
            ordered.forEach(function (item) { marketNames[item.id] = item.name_cn; });
            renderMarketTags();

            var rich = {};
            d.items.forEach(function (item) {
                rich['img' + item.id] = {
                    height: 28,
                    width: 28,
                    borderRadius: 14,
                    backgroundColor: { image: item.avatar }
                };
            });
            marketEl.style.height = Math.max(420, d.items.length * 42 + 48) + 'px';
            marketEl.textContent = '';
            if (marketChart) { marketChart.dispose(); }
            marketChart = echarts.init(marketEl);
            marketChart.setOption({
                tooltip: {
                    trigger: 'axis',
                    formatter: function (params) {
                        var p = params[0];
                        var item = d.items[p.dataIndex];
                        return (item ? item.name_cn : '') + '<br/>身价：' + p.value + ' 万欧元'
                            + (item && item.nation_name ? '<br/>球队：' + item.nation_name : '');
                    }
                },
                grid: { left: 150, right: 72, top: 16, bottom: 36, containLabel: false },
                xAxis: {
                    type: 'value',
                    name: '万欧元',
                    nameGap: 8,
                    max: function (value) {
                        return Math.ceil(value.max * 1.08);
                    }
                },
                yAxis: {
                    type: 'category',
                    data: d.items.map(function (item) { return String(item.id); }),
                    axisLabel: {
                        interval: 0,
                        formatter: function (id) {
                            var item = null;
                            for (var i = 0; i < d.items.length; i++) {
                                if (String(d.items[i].id) === String(id)) { item = d.items[i]; break; }
                            }
                            return '{img' + id + '| }  ' + (item ? item.name_cn : id);
                        },
                        rich: rich
                    }
                },
                series: [{
                    name: '身价(万欧)',
                    type: 'bar',
                    data: d.items.map(function (item) { return item.market_value; }),
                    itemStyle: { color: '#28a745' },
                    label: { show: true, position: 'right', distance: 6 }
                }]
            });
            window.addEventListener('resize', function () { if (marketChart) marketChart.resize(); });
        }).catch(function () { marketEl.textContent = '数据暂不可用，请刷新重试'; });
    }

    // ---------- 球员选择面板 ----------
    var playerModal = new bootstrap.Modal(document.getElementById('playerPickerModal'));
    var pendingPlayerIds = {};
    var pendingPlayerNames = {};

    function hasMarketId(id) {
        id = parseInt(id, 10);
        return marketIds.some(function (x) { return parseInt(x, 10) === id; });
    }

    function loadPlayerOptions(q) {
        var list = document.getElementById('playerPickerList');
        list.innerHTML = '<div class="text-muted small p-2">加载中…</div>';
        fetch('index.php?c=chart&a=playerOptions&q=' + encodeURIComponent(q || '')).then(function (r) {
            return r.json();
        }).then(function (res) {
            if (res.code !== 0 || !res.data || !res.data.length) {
                list.innerHTML = '<div class="text-muted small p-2">未找到匹配球员，可换中文名 / 英文名 / 球队名再试</div>';
                return;
            }
            list.innerHTML = res.data.map(function (p) {
                var id = parseInt(p.id, 10);
                var already = hasMarketId(id);
                var pending = !!pendingPlayerIds[id];
                var checked = (already || pending) ? ' checked' : '';
                var disabled = already ? ' disabled' : '';
                return '<label class="picker-item">' +
                    '<input type="checkbox" value="' + id + '" data-name="' + String(p.name_cn).replace(/"/g, '&quot;') + '"' + checked + disabled + '>' +
                    '<img src="' + p.avatar + '" alt="">' +
                    '<span class="picker-item-text"><strong>' + p.name_cn + '</strong>' +
                    '<small>' + (p.nation_name || '') + ' · ' + p.market_value + ' 万欧'
                    + (already ? ' · 已在榜' : '') + '</small></span></label>';
            }).join('');
            list.querySelectorAll('input[type=checkbox]').forEach(function (cb) {
                cb.addEventListener('change', function () {
                    var id = parseInt(cb.value, 10);
                    var name = cb.getAttribute('data-name') || ('#' + id);
                    if (cb.checked) {
                        pendingPlayerIds[id] = true;
                        pendingPlayerNames[id] = name;
                    } else {
                        delete pendingPlayerIds[id];
                        delete pendingPlayerNames[id];
                    }
                });
            });
        }).catch(function () {
            list.innerHTML = '<div class="text-danger small p-2">加载失败，请重试</div>';
        });
    }

    document.getElementById('btnAddPlayer').addEventListener('click', function () {
        pendingPlayerIds = {};
        pendingPlayerNames = {};
        document.getElementById('playerSearch').value = '';
        loadPlayerOptions('');
        playerModal.show();
    });
    document.getElementById('btnResetMarket').addEventListener('click', function () {
        marketUseCustom = false;
        marketIds = [];
        marketNames = {};
        loadMarket();
    });
    var playerSearchTimer = null;
    document.getElementById('playerSearch').addEventListener('input', function () {
        var q = this.value;
        clearTimeout(playerSearchTimer);
        playerSearchTimer = setTimeout(function () { loadPlayerOptions(q); }, 250);
    });
    document.getElementById('btnConfirmPlayers').addEventListener('click', function () {
        // 同时读取内存勾选与当前 DOM，避免搜索切换导致漏选
        document.querySelectorAll('#playerPickerList input[type=checkbox]:checked:not([disabled])').forEach(function (cb) {
            var id = parseInt(cb.value, 10);
            pendingPlayerIds[id] = true;
            pendingPlayerNames[id] = cb.getAttribute('data-name') || ('#' + id);
        });
        var added = 0;
        Object.keys(pendingPlayerIds).forEach(function (key) {
            var id = parseInt(key, 10);
            if (!hasMarketId(id)) {
                marketIds.push(id);
                marketNames[id] = pendingPlayerNames[id] || ('#' + id);
                added += 1;
            }
        });
        if (added > 0) {
            marketUseCustom = true;
        }
        playerModal.hide();
        loadMarket();
    });

    // ---------- 球队选择面板 ----------
    var nationModal = new bootstrap.Modal(document.getElementById('nationPickerModal'));
    var allNations = [];
    var pendingNationIds = {};

    function renderNationOptions(q) {
        var list = document.getElementById('nationPickerList');
        var kw = (q || '').trim();
        var rows = allNations.filter(function (n) {
            return !kw || n.name_cn.indexOf(kw) !== -1;
        });
        if (!rows.length) {
            list.innerHTML = '<div class="text-muted small p-2">未找到匹配球队</div>';
            return;
        }
        list.innerHTML = rows.map(function (n) {
            var checked = radarIds.indexOf(n.id) !== -1 || pendingNationIds[n.id] ? ' checked' : '';
            var disabled = radarIds.indexOf(n.id) !== -1 ? ' disabled' : '';
            var flag = n.flag ? '<img src="' + n.flag + '" alt="">' : '<span class="picker-flag-placeholder"></span>';
            return '<label class="picker-item">' +
                '<input type="checkbox" value="' + n.id + '"' + checked + disabled + '>' +
                flag +
                '<span class="picker-item-text"><strong>' + n.name_cn + '</strong></span></label>';
        }).join('');
        list.querySelectorAll('input[type=checkbox]').forEach(function (cb) {
            cb.addEventListener('change', function () {
                var id = parseInt(cb.value, 10);
                if (cb.checked) { pendingNationIds[id] = true; }
                else { delete pendingNationIds[id]; }
            });
        });
    }

    document.getElementById('btnAddNation').addEventListener('click', function () {
        pendingNationIds = {};
        document.getElementById('nationSearch').value = '';
        var list = document.getElementById('nationPickerList');
        list.innerHTML = '<div class="text-muted small p-2">加载中…</div>';
        nationModal.show();
        if (allNations.length) {
            renderNationOptions('');
            return;
        }
        fetch('index.php?c=chart&a=nationOptions').then(function (r) { return r.json(); }).then(function (res) {
            allNations = res.data || [];
            renderNationOptions('');
        }).catch(function () {
            list.innerHTML = '<div class="text-danger small p-2">加载失败</div>';
        });
    });
    document.getElementById('nationSearch').addEventListener('input', function () {
        renderNationOptions(this.value);
    });
    document.getElementById('btnConfirmNations').addEventListener('click', function () {
        Object.keys(pendingNationIds).forEach(function (id) {
            id = parseInt(id, 10);
            if (radarIds.indexOf(id) === -1) {
                radarIds.push(id);
                var found = allNations.find(function (n) { return n.id === id; });
                if (found) { radarNames[id] = found.name_cn; }
            }
        });
        nationModal.hide();
        loadRadar();
    });

    // 初始加载
    loadRadar();
    loadMarket();

    // 积分榜（横向条形，滚动）
    render('chartStanding', 'index.php?c=chart&a=standing', function (d) {
        return { tooltip: {}, dataZoom: [{ type: 'slider', yAxisIndex: 0, start: 0, end: 30 }],
            grid: { left: 90, right: 30, top: 10, bottom: 40 },
            xAxis: { type: 'value' }, yAxis: { type: 'category', data: d.categories },
            series: [{ name: d.series[0].name, type: 'bar', data: d.series[0].data, itemStyle: { color: '#0b3d2e' } }] };
    });

    // 占位区块（不纳入已交付图表）
    render('chartSponsor', 'index.php?c=chart&a=sponsor', function (d) {
        return { tooltip: { trigger: 'item' }, legend: { bottom: 0 },
            series: [{ type: 'pie', radius: ['35%', '65%'], data: d.series, label: { formatter: '{b}: {c}' } }] };
    });

    // 占位区块（不纳入已交付图表）
    render('chartHeat', 'index.php?c=chart&a=heat&player=842', function (d) {
        return { tooltip: { trigger: 'axis' }, legend: { data: ['中国热度', '全球热度'] },
            xAxis: { type: 'category', data: d.categories },
            yAxis: { type: 'value', max: 100 },
            series: [{ name: '中国热度', type: 'line', smooth: true, data: d.series[0].data },
                     { name: '全球热度', type: 'line', smooth: true, data: d.series[1].data }] };
    });

    // 占位区块（不纳入已交付图表）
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
