<?php
/**
 * Team: 一路纵队
 * Coding by 阳雨洁（2412806）
 * This is the personal profile data of Yang Yujie for the team page.
 */

class YangProfile
{
    public static function data($id = 4)
    {
        return [
            'id' => $id,
            'team_id' => 1,
            'name' => '阳雨洁',
            'student_id' => '2412806',
            'role' => '队员',
            'avatar' => '',
            'email' => '',
            'github' => 'https://github.com/UstinianLibra',
            'intro' => "负责资讯页面的视觉与交互优化，设计错落式资讯卡片、世界杯主题横幅和悬停动效。\n接入球队国旗与球员图片，完善资讯分类对应的视觉素材展示。\n参与优化响应式布局，并加入足球场地示意与赛事主题装饰。",
            'order_no' => 4,
        ];
    }
}
