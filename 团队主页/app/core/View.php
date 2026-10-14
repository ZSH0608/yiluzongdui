<?php
/**
 * 文件名: View.php
 * 功能  : MVC 框架 —— 视图辅助类（V 层），提供公共模板函数
 * 团队  : 一路纵队
 * 日期  : 2026-09-25
 * 版本  : v1.0
 * 说明  : 提供 HTML 转义、分页等视图层通用工具，视图文件中可直接调用
 */

class View
{
    /**
     * HTML 转义，防止 XSS
     */
    public static function e($str)
    {
        return htmlspecialchars((string)$str, ENT_QUOTES, 'UTF-8');
    }

    /**
     * 生成站点资源路径（相对 public 目录）
     */
    public static function asset($path)
    {
        return 'assets/' . ltrim($path, '/');
    }

    /** 优先使用数据库国旗地址；为空时按中文国名读取项目内置国旗。 */
    public static function flagSrc($flag, $countryName)
    {
        if (!empty($flag)) {
            return $flag;
        }

        static $countryCodes = [
            '墨西哥' => 'mx',
            '南非' => 'za',
            '韩国' => 'kr',
            '捷克' => 'cz',
            '加拿大' => 'ca',
            '波黑' => 'ba',
            '卡塔尔' => 'qa',
            '瑞士' => 'ch',
            '巴西' => 'br',
            '摩洛哥' => 'ma',
            '海地' => 'ht',
            '苏格兰' => 'gb-sct',
            '美国' => 'us',
            '巴拉圭' => 'py',
            '澳大利亚' => 'au',
            '土耳其' => 'tr',
            '德国' => 'de',
            '库拉索' => 'cw',
            '科特迪瓦' => 'ci',
            '厄瓜多尔' => 'ec',
            '荷兰' => 'nl',
            '日本' => 'jp',
            '瑞典' => 'se',
            '突尼斯' => 'tn',
            '比利时' => 'be',
            '埃及' => 'eg',
            '伊朗' => 'ir',
            '新西兰' => 'nz',
            '西班牙' => 'es',
            '佛得角' => 'cv',
            '沙特阿拉伯' => 'sa',
            '乌拉圭' => 'uy',
            '法国' => 'fr',
            '塞内加尔' => 'sn',
            '伊拉克' => 'iq',
            '挪威' => 'no',
            '阿根廷' => 'ar',
            '阿尔及利亚' => 'dz',
            '奥地利' => 'at',
            '约旦' => 'jo',
            '葡萄牙' => 'pt',
            '刚果民主共和国' => 'cd',
            '乌兹别克斯坦' => 'uz',
            '哥伦比亚' => 'co',
            '英格兰' => 'gb-eng',
            '克罗地亚' => 'hr',
            '加纳' => 'gh',
            '巴拿马' => 'pa',
        ];

        $code = $countryCodes[$countryName] ?? null;
        return $code === null ? '' : self::asset('images/flags/' . $code . '.png');
    }

    /** 成员头像：avatar 字段为相对 assets 路径时返回可用 URL，否则空字符串。 */
    public static function memberAvatar($avatar)
    {
        $avatar = trim((string)$avatar);
        if ($avatar === '') {
            return '';
        }
        if (preg_match('#^https?://#i', $avatar)) {
            return $avatar;
        }
        $avatar = ltrim(str_replace('\\', '/', $avatar), '/');
        if (strpos($avatar, 'assets/') === 0) {
            $avatar = substr($avatar, 7);
        }
        if (is_file(APP_ROOT . '/public/assets/' . $avatar)) {
            return self::asset($avatar);
        }
        return '';
    }

    /** 优先使用管理员上传或已授权的本地球员照片；缺失时显示备用插画。 */
    public static function playerAvatar($id)
    {
        $id = (int)$id;
        foreach (['uploads/avatars', 'images/players'] as $directory) {
            foreach (['jpg', 'jpeg', 'png', 'webp', 'svg'] as $extension) {
                $path = $directory . '/' . $id . '.' . $extension;
                if (is_file(APP_ROOT . '/public/assets/' . $path)) {
                    return self::asset($path);
                }
            }
        }

        return self::asset('images/player-placeholder.svg');
    }

    /** 已打包球员照片的作者、许可和 Wikimedia Commons 来源。 */
    public static function playerPhotoCredit($id)
    {
        static $credits = null;
        if ($credits === null) {
            $creditFile = APP_ROOT . '/public/assets/images/players/attribution.json';
            $decodedCredits = is_file($creditFile)
                ? json_decode(file_get_contents($creditFile), true)
                : [];
            $credits = is_array($decodedCredits) ? $decodedCredits : [];
        }

        return $credits[(string)(int)$id] ?? null;
    }

    /** 种子赛程使用 UTC；显示时显式转换为北京时间，避免服务器时区影响。 */
    public static function matchTime($value, $format = 'n月j日')
    {
        $time = new DateTimeImmutable($value, new DateTimeZone('UTC'));
        return $time->setTimezone(new DateTimeZone('Asia/Shanghai'))->format($format);
    }

    /**
     * 生成控制器/方法路由链接
     * @param string $controller 控制器名（小写，如 nation）
     * @param string $action     方法名（如 index）
     * @param array  $params     额外参数
     */
    public static function url($controller, $action, $params = [])
    {
        $query = http_build_query(array_merge(['c' => $controller, 'a' => $action], $params));
        return 'index.php?' . $query;
    }

    /**
     * 生成分页 HTML（窗口页码 + 可换行多行，保留 c/a 等查询参数）
     * @param int    $total    总记录数
     * @param int    $pageSize 每页条数
     * @param int    $page     当前页
     * @param string $baseUrl  分页链接前缀（含 ?c=&a=）
     */
    public static function pagination($total, $pageSize, $page, $baseUrl = 'index.php')
    {
        $totalPages = max(1, (int)ceil($total / max(1, (int)$pageSize)));
        if ($totalPages <= 1) {
            return '';
        }
        $page = max(1, min((int)$page, $totalPages));
        $sep = strpos($baseUrl, '?') === false ? '?' : '&';

        $pages = self::paginationWindow($page, $totalPages, 2);
        $html = '<nav class="pager-wrap" aria-label="分页">';
        $html .= '<div class="pager-meta">第 ' . $page . ' / ' . $totalPages . ' 页</div>';
        $html .= '<ul class="pagination pagination-multiline">';

        $prevDisabled = $page <= 1 ? ' disabled' : '';
        $prevHref = $page <= 1 ? '#' : $baseUrl . $sep . 'page=' . ($page - 1);
        $html .= '<li class="page-item' . $prevDisabled . '"><a class="page-link" href="' . $prevHref . '">上一页</a></li>';

        $prev = 0;
        foreach ($pages as $i) {
            if ($prev && $i > $prev + 1) {
                $html .= '<li class="page-item disabled"><span class="page-link">…</span></li>';
            }
            $active = $i == $page ? ' active' : '';
            $html .= '<li class="page-item' . $active . '"><a class="page-link" href="' . $baseUrl . $sep . 'page=' . $i . '">' . $i . '</a></li>';
            $prev = $i;
        }

        $nextDisabled = $page >= $totalPages ? ' disabled' : '';
        $nextHref = $page >= $totalPages ? '#' : $baseUrl . $sep . 'page=' . ($page + 1);
        $html .= '<li class="page-item' . $nextDisabled . '"><a class="page-link" href="' . $nextHref . '">下一页</a></li>';
        $html .= '</ul></nav>';
        return $html;
    }

    /** 生成带首尾与当前窗口的页码列表 */
    private static function paginationWindow($page, $totalPages, $radius = 2)
    {
        $set = [1, $totalPages];
        for ($i = $page - $radius; $i <= $page + $radius; $i++) {
            if ($i >= 1 && $i <= $totalPages) {
                $set[] = $i;
            }
        }
        // 页数不多时全部展开，交给 CSS 多行换行展示
        if ($totalPages <= 20) {
            $set = range(1, $totalPages);
        }
        $set = array_values(array_unique($set));
        sort($set, SORT_NUMERIC);
        return $set;
    }
}
