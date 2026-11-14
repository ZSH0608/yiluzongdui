<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the player list page view.
 */

?>
<div class="container">
    <h2 class="page-title">参赛球员（<?php echo $total; ?> 人，按身价排序）</h2>
    <div class="table-responsive card-custom">
        <table class="table table-hover mb-0">
            <thead><tr><th>姓名</th><th>球队</th><th>位置</th><th>年龄</th><th>俱乐部</th><th>身价(万欧)</th></tr></thead>
            <tbody>
            <?php foreach ($players as $p): ?>
                <tr>
                    <td><a href="<?php echo View::url('player', 'detail', ['id' => $p['id']]); ?>"><?php echo View::e($p['name']); ?></a></td>
                    <td><?php echo View::e($p['nation_name']); ?></td>
                    <td><?php echo View::e($p['position']); ?></td>
                    <td><?php echo $p['age'] !== null ? (int)$p['age'] : '—'; ?></td>
                    <td><?php echo View::e($p['club']); ?></td>
                    <td><?php echo $p['market_value'] !== null ? number_format((float)$p['market_value'], 0) : '—'; ?></td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
    <div class="d-flex justify-content-center mt-3">
        <?php echo View::pagination($total, $pageSize, $page, View::url('player', 'index')); ?>
    </div>
</div>
