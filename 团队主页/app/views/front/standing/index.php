<?php
/**
 * 文件名: index.php
 * 功能  : 积分榜视图（参照必应世界杯积分榜：排名+国旗+球队+已赛+胜+负+平+进+失+净胜+积分）
 * 团队  : 一路纵队
 * 日期  : 2026-10-04
 */
?>
<div class="container">
    <h2 class="page-title">小组积分榜</h2>
    <?php foreach ($groups as $g): ?>
        <?php $gn = $g['group_name']; ?>
        <div class="card-custom mb-4 p-3">
            <h5 class="mb-2"><?php echo View::e($gn); ?> 组</h5>
            <div class="table-responsive">
                <table class="table table-sm table-hover mb-0 align-middle">
                    <thead><tr>
                        <th class="text-center">排名</th><th>球队</th>
                        <th class="text-center">已赛</th><th class="text-center">胜</th><th class="text-center">负</th><th class="text-center">平</th>
                        <th class="text-center">进</th><th class="text-center">失</th><th class="text-center">净胜</th><th class="text-center">积分</th>
                    </tr></thead>
                    <tbody>
                    <?php $rank = 1; foreach ($standings[$gn] as $s): ?>
                        <tr class="<?php echo $rank <= 2 ? 'table-success' : ''; ?>">
                            <td class="text-center"><?php echo $rank++; ?></td>
                            <td><a class="text-dark" href="<?php echo View::url('nation', 'detail', ['id' => $s['nation_id']]); ?>"><img class="flag-sm" src="<?php echo View::e(View::flagSrc($s['flag'], $s['name_cn'])); ?>" alt="<?php echo View::e($s['name_cn']); ?>国旗"><?php echo View::e($s['name_cn']); ?></a></td>
                            <td class="text-center"><?php echo (int)$s['played']; ?></td>
                            <td class="text-center"><?php echo (int)$s['win']; ?></td>
                            <td class="text-center"><?php echo (int)$s['loss']; ?></td>
                            <td class="text-center"><?php echo (int)$s['draw']; ?></td>
                            <td class="text-center"><?php echo (int)$s['goals_for']; ?></td>
                            <td class="text-center"><?php echo (int)$s['goals_against']; ?></td>
                            <td class="text-center"><?php echo (int)$s['goal_diff']; ?></td>
                            <td class="text-center fw-bold"><?php echo (int)$s['points']; ?></td>
                        </tr>
                    <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    <?php endforeach; ?>
    <p class="text-muted small">注：前两名晋级淘汰赛（绿色标注）。</p>
</div>
