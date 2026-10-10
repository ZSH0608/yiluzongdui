<?php
/**
 * 文件名: index.php
 * 功能  : 赛程与对阵图视图（完整淘汰赛对阵树 + 小组赛）
 * 团队  : 一路纵队
 * 日期  : 2026-10-05
 */
?>
<div class="container">
    <h2 class="page-title">赛程与对阵图</h2>

    <h3 class="section-title">🏆 淘汰赛对阵树</h3>
    <div class="bracket-scroll">
        <div class="bracket">
            <?php $totalRounds = count($stages); ?>
            <?php foreach ($stages as $si => $stage): ?>
                <?php $matches = $bracketRounds[$stage] ?? []; if (!$matches) continue; ?>
                <?php $isLast = ($si === $totalRounds - 1); ?>
                <div class="bracket-round">
                    <div class="bracket-round-title"><?php echo $stage; ?></div>
                    <?php foreach ($matches as $j => $m): ?>
                        <?php
                            $cls = $isLast ? '' : ($j % 2 === 0 ? 'top' : 'bottom');
                            $homeWin = ($m['winner_id'] === $m['home_nation_id']);
                            $awayWin = ($m['winner_id'] === $m['away_nation_id']);
                        ?>
                        <div class="bracket-match <?php echo $cls; ?>">
                            <div class="bracket-team <?php echo $homeWin ? 'winner' : ''; ?>">
                                <img class="flag-sm" src="<?php echo View::e(View::flagSrc($m['home_flag'], $m['home_name'])); ?>" alt="<?php echo View::e($m['home_name']); ?>国旗">
                                <span><?php echo View::e($m['home_name']); ?></span>
                                <span class="score"><?php echo (int)$m['home_score']; ?></span>
                            </div>
                            <div class="bracket-team <?php echo $awayWin ? 'winner' : ''; ?>">
                                <img class="flag-sm" src="<?php echo View::e(View::flagSrc($m['away_flag'], $m['away_name'])); ?>" alt="<?php echo View::e($m['away_name']); ?>国旗">
                                <span><?php echo View::e($m['away_name']); ?></span>
                                <span class="score"><?php echo (int)$m['away_score']; ?></span>
                            </div>
                            <?php if ($m['home_score'] == $m['away_score']): ?><div class="bracket-pen">点球决胜</div><?php endif; ?>
                        </div>
                    <?php endforeach; ?>
                </div>
            <?php endforeach; ?>
        </div>
    </div>

    <h3 class="section-title mt-4">🗓️ 小组赛赛程</h3>
    <div class="row g-3">
        <?php foreach ($groups as $g): ?>
            <div class="col-12 col-md-6">
                <div class="card-custom p-3">
                    <h6 class="mb-2"><?php echo View::e($g['group_name']); ?> 组</h6>
                    <table class="table table-sm table-hover mb-0 align-middle">
                        <tbody>
                        <?php foreach ($groupMatches[$g['group_name']] as $m): ?>
                            <tr>
                                <td class="text-muted small text-nowrap"><?php echo View::e($m['match_time']); ?></td>
                                <td class="text-end"><img class="flag-sm" src="<?php echo View::e(View::flagSrc($m['home_flag'], $m['home_name'])); ?>" alt="<?php echo View::e($m['home_name']); ?>国旗"><?php echo View::e($m['home_name']); ?></td>
                                <td class="text-center fw-bold"><?php echo (int)$m['home_score']; ?>-<?php echo (int)$m['away_score']; ?></td>
                                <td><img class="flag-sm" src="<?php echo View::e(View::flagSrc($m['away_flag'], $m['away_name'])); ?>" alt="<?php echo View::e($m['away_name']); ?>国旗"><?php echo View::e($m['away_name']); ?></td>
                            </tr>
                        <?php endforeach; ?>
                        </tbody>
                    </table>
                </div>
            </div>
        <?php endforeach; ?>
    </div>
</div>
