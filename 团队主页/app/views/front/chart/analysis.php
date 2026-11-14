<?php
/**
 * Team: 一路纵队
 * Coding by 何熹淳（2410721）
 * This is the shooting accuracy and goal-time analysis panel view.
 */

 ?>
<section class="match-analysis mb-4" aria-labelledby="analysisTitle">
    <div class="analysis-heading">
        <div><h3 id="analysisTitle">比赛统计</h3></div>
        <form id="analysisFilters" class="analysis-filters">
            <label>赛事阶段<select id="analysisStage" class="form-select form-select-sm">
                <option value="">全部阶段</option>
                <?php foreach ($analysisFilters['stages'] as $s): ?>
                    <option value="<?php echo View::e($s['stage']); ?>" <?php echo $s['stage'] === '小组赛' ? 'selected' : ''; ?>><?php echo View::e($s['stage']); ?></option>
                <?php endforeach; ?>
            </select></label>
            <label>小组<select id="analysisGroup" class="form-select form-select-sm">
                <option value="0">全部小组</option>
                <?php foreach ($analysisFilters['groups'] as $g): ?>
                    <option value="<?php echo (int)$g['id']; ?>"><?php echo View::e($g['group_name']); ?> 组</option>
                <?php endforeach; ?>
            </select></label>
            <button class="btn btn-sm btn-outline-success" type="submit">刷新数据</button>
        </form>
    </div>
    <p id="analysisStatus" class="analysis-status" role="status" aria-live="polite">加载中…</p>
    <div class="row g-3">
        <div class="col-12 col-xl-6"><div class="chart-box h-100">
            <span class="analysis-number">01</span><h4 class="h5">球队射正率对比</h4>
            <p class="analysis-note">累计射正次数 ÷ 累计射门次数 × 100%；展示有射门数据球队的前 10 名。</p>
            <div id="chartShooting" class="analysis-chart" role="img" aria-label="球队射正率柱状图，下方提供完整数据表"></div>
            <p class="analysis-note mb-0">悬停查看射正、射门次数和统计场次；零射门显示“—”。</p>
        </div></div>
        <div class="col-12 col-xl-6"><div class="chart-box h-100">
            <span class="analysis-number">02</span><h4 class="h5">进球时间分布</h4>
            <p class="analysis-note">按记录分钟统计，含乌龙球，不含点球大战。</p>
            <div id="chartGoalTiming" class="analysis-chart" role="img" aria-label="进球时间分布柱状图，下方提供完整数据表"></div>
            <p class="analysis-note mb-0">分钟记录未区分补时与加时；图中数值为进球数。</p>
        </div></div>
    </div>
    <details class="analysis-details"><summary>查看原始次数、覆盖情况与数据来源</summary>
        <p id="analysisSource" class="analysis-note mt-3"></p>
        <div class="table-responsive"><table class="table table-sm"><caption>射正率明细（按射正率降序）；覆盖不全时仅计算有数据的比赛</caption>
            <thead><tr><th>球队</th><th>覆盖／已赛</th><th>射正</th><th>射门</th><th>射正率</th></tr></thead>
            <tbody id="shootingRows"></tbody></table></div>
        <div class="table-responsive"><table class="table table-sm"><caption>原始分钟分段；无效分钟单独列出，不纳入柱形</caption>
            <thead><tr><th>源分钟</th><th>进球数</th></tr></thead><tbody id="timingRows"></tbody></table></div>
        <a href="https://github.com/mominullptr/FIFA-World-Cup-2026-Dataset" target="_blank" rel="noopener">第三方数据来源</a>
    </details>
</section>
<script src="<?php echo View::asset('js/match-analysis.js'); ?>"></script>
