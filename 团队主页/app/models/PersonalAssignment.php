<?php
/** 何熹淳 2410721：随仓库分发的个人作业清单，无需重新导入数据库。 */
class PersonalAssignment
{
    public static function all()
    {
        $titles = [1 => 'Web 前端初探', 2 => '页面原型与模板选型', 3 => 'WordPress 建站'];
        $items = [];
        foreach ($titles as $number => $title) {
            $id = '2410721-' . $number;
            $items[] = [
                'id' => $id,
                'title' => '何熹淳（2410721）· 作业' . $number . '：' . $title,
                'filename' => '作业' . $number . '(2410721_何熹淳).zip',
                'file_path' => 'index.php?c=resource&a=personal&id=' . $id,
                'upload_time' => '2026-10-07',
            ];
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
