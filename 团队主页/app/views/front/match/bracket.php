<?php
// Mirrored bracket: the final's home/away feeder trees meet at the centre.
$positions = [];
$labels = ['32强' => '32 强赛', '16强' => '16 强赛', '8强' => '四分之一决赛', '半决赛' => '半决赛'];
foreach (array_slice($stages, 0, 4) as $r => $stage) {
    $round = $bracketRounds[$stage] ?? [];
    $half = (int)ceil(count($round) / 2);
    foreach ($round as $i => $match) {
        $side = $i < $half ? 'left' : 'right';
        $j = $i % max(1, $half);
        $positions[] = ['match' => $match, 'x' => $side === 'left' ? $r * 150 : 1440 - $r * 150,
            'y' => 66 + ((2 ** $r) * ($j + 0.5)) * 118 - 50,
            'stage' => $stage, 'side' => $side, 'round' => $r, 'index' => $j];
    }
}
$final = $bracketRounds['决赛'][0] ?? null;
$finalY = 66 + 4 * 118 - 100;
?>
<section class="tournament-panel" aria-label="淘汰赛对阵图">
    <div class="tournament-toolbar"><h3>淘汰赛对阵图</h3><span>全场比分 · 括号内为点球比分</span></div>
    <?php if (!$final): ?><p class="p-4">暂无完整淘汰赛对阵数据。</p><?php else: ?>
    <div class="tournament-scroll" tabindex="0" aria-label="左右滚动查看完整对阵图">
    <div class="tournament-tree">
        <?php foreach ([0,1,2,3,5,6,7,8] as $col): ?>
            <div class="tournament-round-label" style="left:<?php echo $col < 4 ? $col * 150 : 1440 - (8 - $col) * 150; ?>px"><?php echo $labels[$stages[$col < 4 ? $col : 8 - $col]]; ?></div>
        <?php endforeach; ?>
        <div class="tournament-round-label final-label">决赛</div>
        <svg class="tournament-lines" width="1620" height="1040" viewBox="0 0 1620 1040" aria-hidden="true">
        <?php foreach ($positions as $node):
            $right = $node['side'] === 'right';
            $x1 = $node['x'] + ($right ? 0 : 180);
            $y1 = $node['y'] + 50;
            $r = $node['round'];
            $x2 = $r === 3 ? ($right ? 950 : 670) : $node['x'] + ($right ? 30 : 150);
            $y2 = $r === 3 ? $finalY + 100 : 66 + ((2 ** ($r + 1)) * (floor($node['index'] / 2) + 0.5)) * 118;
            $mid = ($x1 + $x2) / 2;
        ?>
            <path d="M<?php echo "$x1 $y1 H$mid V$y2 H$x2"; ?>"/>
        <?php endforeach; ?>
        </svg>
        <?php foreach ($positions as $node): $m = $node['match']; ?>
            <article class="tournament-match" style="left:<?php echo $node['x']; ?>px;top:<?php echo $node['y']; ?>px">
                <div class="tournament-meta"><time><?php echo View::e(date('n月j日', strtotime($m['match_time']))); ?></time><span><?php echo (int)$m['status'] === 2 ? '全场' : '未结束'; ?></span></div>
                <?php foreach (['home','away'] as $side): $won = $m['winner_id'] === $m[$side . '_nation_id']; ?>
                    <div class="tournament-team <?php echo $won ? 'is-winner' : ''; ?>">
                        <img src="<?php echo View::e(View::flagSrc($m[$side . '_flag'], $m[$side . '_name'])); ?>" alt="">
                        <span class="tournament-name" title="<?php echo View::e($m[$side . '_name']); ?>"><?php echo View::e($m[$side . '_name']); ?></span>
                        <span class="tournament-score"><?php echo (int)$m['status'] === 2 ? (int)$m[$side . '_score'] : '—'; ?><?php if ($m[$side . '_penalty'] !== null): ?> <small>(<?php echo $m[$side . '_penalty']; ?>)</small><?php endif; ?></span>
                    </div>
                <?php endforeach; ?>
            </article>
        <?php endforeach; ?>
        <article class="tournament-final" style="top:<?php echo $finalY; ?>px">
            <h4>决赛</h4><div class="final-contest">
            <?php foreach (['home','away'] as $side): ?>
                <div><img src="<?php echo View::e(View::flagSrc($final[$side . '_flag'], $final[$side . '_name'])); ?>" alt=""><strong><?php echo View::e($final[$side . '_name']); ?></strong></div>
                <?php if ($side === 'home'): ?><div class="final-result"><time><?php echo View::e(date('n月j日', strtotime($final['match_time']))); ?> · <?php echo (int)$final['status'] === 2 ? '全场' : '未结束'; ?></time><b><?php echo (int)$final['status'] === 2 ? (int)$final['home_score'] . ' - ' . (int)$final['away_score'] : '—'; ?></b></div><?php endif; ?>
            <?php endforeach; ?></div>
            <p><?php echo View::e($final['venue']); ?></p>
        </article>
        <?php if ($thirdPlace): $m = $thirdPlace; ?>
        <article class="tournament-third" style="top:<?php echo $finalY + 216; ?>px"><h4>季军赛</h4>
            <div class="tournament-meta"><time><?php echo View::e(date('n月j日', strtotime($m['match_time']))); ?></time><span><?php echo (int)$m['status'] === 2 ? '全场' : '未结束'; ?></span></div>
            <?php foreach (['home','away'] as $side): ?><div class="tournament-team"><img src="<?php echo View::e(View::flagSrc($m[$side . '_flag'], $m[$side . '_name'])); ?>" alt=""><span class="tournament-name"><?php echo View::e($m[$side . '_name']); ?></span><span class="tournament-score"><?php echo (int)$m['status'] === 2 ? (int)$m[$side . '_score'] : '—'; ?></span></div><?php endforeach; ?>
        </article><?php endif; ?>
    </div></div>
    <p class="tournament-hint">左右滚动查看完整对阵图</p>
    <?php endif; ?>
</section>
<script>
document.addEventListener('DOMContentLoaded', function () {
    var area = document.querySelector('.tournament-scroll');
    if (area) { area.scrollLeft = (area.scrollWidth - area.clientWidth) / 2; }
});
</script>
