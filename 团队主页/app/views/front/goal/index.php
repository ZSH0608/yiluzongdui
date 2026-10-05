<?php
/**
 * 文件名: index.php
 * 功能  : 射手榜视图（头像 + 中文名，TOP10/TOP50）
 * 团队  : 一路纵队
 * 日期  : 2026-10-04
 */
?>
<div class="container">
    <h2 class="page-title">射手榜 <small class="text-muted">共 <?php echo $totalGoals; ?> 粒进球</small></h2>
    <div class="mb-3">
        <a class="btn btn-sm <?php echo $limit == 10 ? 'btn-success' : 'btn-outline-success'; ?>" href="<?php echo View::url('goal', 'index', ['top' => 10]); ?>">TOP10</a>
        <a class="btn btn-sm <?php echo $limit == 50 ? 'btn-success' : 'btn-outline-success'; ?>" href="<?php echo View::url('goal', 'index', ['top' => 50]); ?>">完整 TOP50</a>
    </div>
    <div class="table-responsive card-custom">
        <table class="table table-hover mb-0 align-middle">
            <thead><tr><th>排名</th><th>球员</th><th>球队</th><th>位置</th><th>进球数</th></tr></thead>
            <tbody>
            <?php $rank = 1; foreach ($scorers as $s): ?>
                <tr>
                    <td><?php echo [1 => '🥇', 2 => '🥈', 3 => '🥉'][$rank] ?? $rank; ?></td>
                    <td>
                        <a class="text-dark" href="<?php echo View::url('player', 'detail', ['id' => $s['player_id']]); ?>">
                            <img src="<?php echo View::asset('uploads/avatars/' . $s['player_id'] . '.svg'); ?>" onerror="this.onerror=null;this.src='<?php echo View::asset('uploads/avatars/default.svg'); ?>';" class="player-avatar-sm" alt="">
                            <?php echo Translate::player($s['player_name']); ?>
                        </a>
                    </td>
                    <td><a class="text-dark" href="<?php echo View::url('nation', 'detail', ['id' => $s['nation_id']]); ?>"><img class="flag-sm" src="<?php echo View::e($s['nation_flag']); ?>" alt=""><?php echo View::e($s['nation_name']); ?></a></td>
                    <td><?php echo View::e($s['position']); ?></td>
                    <td><span class="badge bg-warning text-dark fs-6"><?php echo (int)$s['goals']; ?></span></td>
                </tr>
            <?php $rank++; endforeach; ?>
            </tbody>
        </table>
    </div>
</div>
