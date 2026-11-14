<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the admin standing management view.
 */

?>
<div class="admin-card">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h5 class="mb-0">积分榜管理（<?php echo count($standings); ?> 条）</h5>
        <a class="btn btn-warning btn-sm" href="<?php echo View::url('adminStanding', 'recalc'); ?>" onclick="return confirm('将根据比赛结果重算积分榜，确认？')">🔄 重新计算积分榜</a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover table-sm mb-0">
            <thead><tr><th>小组</th><th>球队</th><th>已赛</th><th>胜</th><th>平</th><th>负</th><th>进</th><th>失</th><th>净胜</th><th>积分</th></tr></thead>
            <tbody>
            <?php foreach ($standings as $s): ?>
                <tr>
                    <td><?php echo View::e($s['group_name']); ?>组</td>
                    <td><?php echo View::e($s['name_cn']); ?></td>
                    <td><?php echo (int)$s['played']; ?></td>
                    <td><?php echo (int)$s['win']; ?></td>
                    <td><?php echo (int)$s['draw']; ?></td>
                    <td><?php echo (int)$s['loss']; ?></td>
                    <td><?php echo (int)$s['goals_for']; ?></td>
                    <td><?php echo (int)$s['goals_against']; ?></td>
                    <td><?php echo (int)$s['goal_diff']; ?></td>
                    <td class="fw-bold"><?php echo (int)$s['points']; ?></td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</div>
