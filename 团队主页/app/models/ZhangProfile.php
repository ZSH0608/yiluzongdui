<?php
/**
 * 文件名: ZhangProfile.php
 * 功能  : 队长张书晗个人资料（头像与简介覆盖，兼容已安装库）
 * 团队  : 一路纵队
 * 日期  : 2026-10-14
 */
class ZhangProfile
{
    public static function data($id = 1)
    {
        return [
            'id'         => $id,
            'team_id'    => 1,
            'name'       => '张书晗',
            'student_id' => '2413157',
            'role'       => '队长',
            'avatar'     => 'images/members/2413157.jpg',
            'email'      => '',
            'github'     => 'https://github.com/ZSH0608',
            'intro'      => "负责项目统筹与整体前后端 MVC 框架搭建，完成首页、团队、球队、赛程、积分榜、射手榜、数据大屏、资讯、留言板、作业下载及后台管理等核心页面。\n近期优化首页展示、数据大屏交互（身价榜/雷达图）与后台球员管理（中文名、搜索与分页）。",
            'order_no'   => 1,
        ];
    }
}
