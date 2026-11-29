<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the team homework checklist scanned from data/team.
 */

class TeamAssignment
{
    const TEAM_NAME = '一路纵队';

    /** 团队作业编号 => 名称 */
    const TITLES = [1 => '需求文档', 2 => '设计文档', 3 => '实现文档', 4 => '用户手册', 5 => '部署文档', 6 => '项目展示', 7 => '演示视频'];

    /** 个别团队作业使用固定文件名，不走 一路纵队_标题 前缀匹配 */
    const FIXED_FILENAMES = [7 => '演示.mp4'];

    const EXTENSIONS = ['pdf', 'ppt', 'pptx', 'doc', 'docx', 'md', 'zip', 'mp4'];

    /** 学号串，如 2413157_2410721_2412806_xxxxxxx */
    public static function studentIds()
    {
        return implode('_', array_column(PersonalAssignment::members(), 'student_id'));
    }

    public static function all()
    {
        $dir = APP_ROOT . '/data/team/';
        $files = is_dir($dir) ? scandir($dir) : [];
        $items = [];
        foreach (self::TITLES as $number => $title) {
            $prefix = self::TEAM_NAME . '_' . $title;
            $found = null;
            if (isset(self::FIXED_FILENAMES[$number]) && is_file($dir . self::FIXED_FILENAMES[$number])) {
                $found = self::FIXED_FILENAMES[$number];
            }
            foreach ($files as $file) {
                if ($found !== null) {
                    break;
                }
                $ext = strtolower(pathinfo($file, PATHINFO_EXTENSION));
                if (str_starts_with($file, $prefix) && in_array($ext, self::EXTENSIONS, true) && is_file($dir . $file)) {
                    $found = $file;
                    break;
                }
            }
            $items[] = [
                'id'        => $number,
                'title'     => '团队作业' . $number . '：' . $title,
                'filename'  => $found ?? $prefix . '(' . self::studentIds() . ').pdf',
                'path'      => $found !== null ? $dir . $found : null,
                'available' => $found !== null,
                'size'      => $found !== null ? filesize($dir . $found) : 0,
                'file_path' => 'index.php?c=resource&a=team&id=' . $number,
            ];
        }
        return $items;
    }

    public static function find($id)
    {
        foreach (self::all() as $item) {
            if ((string)$item['id'] === (string)$id) {
                return $item;
            }
        }
        return null;
    }
}
