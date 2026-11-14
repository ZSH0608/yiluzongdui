<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）、张哲宇（2412101）、何熹淳（2410721）
 * This is the player detail page view.
 */

?>
<div class="container">
    <div class="card-custom">
        <div class="row align-items-center">
            <div class="col-md-3 text-center">
                <?php $photoCredit = View::playerPhotoCredit($player['id']); ?>
                <img src="<?php echo View::playerAvatar($player['id']); ?>" class="player-avatar-lg" alt="<?php echo View::e(Translate::player($player['name'])); ?>球员照片">
                <?php if ($photoCredit): ?>
                    <a class="player-photo-credit mt-2" href="<?php echo View::e($photoCredit['source_url']); ?>" target="_blank" rel="noopener noreferrer">
                        图片：<?php echo View::e($photoCredit['artist']); ?> · <?php echo View::e($photoCredit['license']); ?>
                    </a>
                <?php endif; ?>
            </div>
            <div class="col-md-9">
                <h2 class="mb-1"><?php echo Translate::player($player['name']); ?></h2>
                <?php if ($player['name'] !== Translate::player($player['name'])): ?>
                    <div class="text-muted small mb-2"><?php echo View::e($player['name']); ?></div>
                <?php endif; ?>
                <table class="table">
                    <tr><th style="width:140px;">所属球队</th><td><a href="<?php echo View::url('nation', 'detail', ['id' => $nation['id']]); ?>"><?php echo View::e($nation['name_cn']); ?></a></td></tr>
                    <tr><th>球衣号码</th><td><?php echo View::e($player['number'] ?: '—'); ?> 号</td></tr>
                    <tr><th>位置</th><td><?php echo View::e($player['position']); ?></td></tr>
                    <tr><th>所属俱乐部</th><td><?php echo Translate::club($player['club']); ?></td></tr>
                    <tr><th>年龄 / 身高</th><td><?php echo $player['age'] !== null ? (int)$player['age'] . ' 岁' : '—'; ?> / <?php echo View::e($player['height'] ?: '—'); ?> cm</td></tr>
                    <tr><th>市场身价</th><td><?php echo $player['market_value'] !== null ? number_format((float)$player['market_value'], 0) . ' 万欧元' : '—'; ?></td></tr>
                </table>
            </div>
        </div>
    </div>
    <button class="btn btn-outline-secondary mt-3" onclick="history.back()">← 返回</button>
</div>
