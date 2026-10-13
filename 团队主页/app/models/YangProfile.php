<?php
/** 已确认的队员丙资料；用于已安装数据库与新安装保持一致。 */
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
