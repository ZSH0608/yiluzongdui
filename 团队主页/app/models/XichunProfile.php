<?php
/**
 * Team: 一路纵队
 * Coding by 何熹淳（2410721）
 * This is the personal profile data of He Xichun for the team page.
 */

class XichunProfile
{
    public static function data($id = 2410721)
    {
        return ['id' => $id, 'team_id' => 1, 'name' => '何熹淳', 'student_id' => '2410721',
            'role' => '队员', 'avatar' => '', 'email' => '', 'github' => 'https://github.com/XichunHe',
            'intro' => "群昵称：花开富贵。\n负责球队射正率和进球时间分布图表，完成筛选交互、统计口径说明及数据校验。\n参与首页图片、手机布局和淘汰赛对阵图调整，完成个人作业下载接入。",
            'order_no' => 6];
    }
}
