<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）、何熹淳（2410721）、阳雨洁（2412806）、张哲宇（2412101）
 * This is the personal homework list used by the assignment download page.
 */

class PersonalAssignment
{
    /** 个人作业编号 => 名称（与作业要求 PPT 一致） */
    const TITLES = [1 => 'Web 前端初探', 2 => 'Web 前端设计', 3 => '开源建站工具初试'];

    /** 组员名单：作业文件放在 data/personal/学号_姓名/作业N(学号_姓名).zip */
    public static function members()
    {
        return [
            ['student_id' => '2413157', 'name' => '张书晗', 'role' => '队长'],
            ['student_id' => '2410721', 'name' => '何熹淳', 'role' => '队员'],
            ['student_id' => '2412806', 'name' => '阳雨洁', 'role' => '队员'],
            ['student_id' => '2412101', 'name' => '张哲宇', 'role' => '队员'],
        ];
    }

    /** 按组员分组的作业列表，未上传的作业 available 为 false */
    public static function grouped()
    {
        $groups = [];
        foreach (self::members() as $member) {
            $tag = $member['student_id'] . '_' . $member['name'];
            $items = [];
            foreach (self::TITLES as $number => $title) {
                $id = $member['student_id'] . '-' . $number;
                $filename = '作业' . $number . '(' . $tag . ').zip';
                $path = APP_ROOT . '/data/personal/' . $tag . '/' . $filename;
                $available = is_file($path);
                $items[] = [
                    'id'        => $id,
                    'title'     => $member['name'] . '（' . $member['student_id'] . '）· 作业' . $number . '：' . $title,
                    'filename'  => $filename,
                    'path'      => $path,
                    'available' => $available,
                    'size'      => $available ? filesize($path) : 0,
                    'file_path' => 'index.php?c=resource&a=personal&id=' . rawurlencode($id),
                ];
            }
            $groups[] = ['member' => $member, 'items' => $items];
        }
        return $groups;
    }

    public static function all()
    {
        $items = [];
        foreach (self::grouped() as $group) {
            $items = array_merge($items, $group['items']);
        }
        return $items;
    }

    public static function find($id)
    {
        if (!is_string($id)) {
            return null;
        }
        foreach (self::all() as $item) {
            if ($item['id'] === $id) {
                return $item;
            }
        }
        return null;
    }
}
