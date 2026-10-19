<?php
/**
 * 文件名: Translate.php
 * 功能  : 中文翻译辅助类（大洲 / 俱乐部 / 球员姓名）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-04
 * 版本  : v1.0
 * 说明  : 数据源为英文，前台展示时调用本类翻译为中文；未收录的返回原文
 */
class Translate
{
    /** 大洲中文映射 */
    private static $conf = [
        'UEFA'      => '欧洲',
        'CONMEBOL'  => '南美洲',
        'CONCACAF'  => '中北美及加勒比',
        'AFC'       => '亚洲',
        'CAF'       => '非洲',
        'OFC'       => '大洋洲',
    ];

    /** 俱乐部中文映射（常见俱乐部） */
    private static $club = [
        'Manchester City FC' => '曼城',
        'FC Bayern München' => '拜仁慕尼黑',
        'Paris Saint-Germain' => '巴黎圣日耳曼',
        'Arsenal FC' => '阿森纳',
        'FC Barcelona' => '巴塞罗那',
        'Atlético De Madrid' => '马德里竞技',
        'Manchester United FC' => '曼联',
        'Al Hilal SC' => '利雅得新月',
        'Crystal Palace FC' => '水晶宫',
        'Borussia Dortmund' => '多特蒙德',
        'Galatasaray SK' => '加拉塔萨雷',
        'Fenerbahçe SK' => '费内巴切',
        'AC Milan' => 'AC米兰',
        'PSV Eindhoven' => '埃因霍温',
        'SK Slavia Praha' => '布拉格斯拉维亚',
        'Sunderland AFC' => '桑德兰',
        'Liverpool FC' => '利物浦',
        'Real Madrid C. F.' => '皇家马德里',
        'CR Flamengo' => '弗拉门戈',
        'Al Ahli FC' => '吉达国民',
        'Al Ahly FC' => '开罗国民',
        'Aston Villa FC' => '阿斯顿维拉',
        'Chelsea FC' => '切尔西',
        'Al Nassr FC' => '利雅得胜利',
        'Mamelodi Sundowns FC' => '马梅洛迪日落',
        'Orlando Pirates FC' => '奥兰多海盗',
        'Celtic FC' => '凯尔特人',
        'TSG Hoffenheim' => '霍芬海姆',
        'Villarreal CF' => '比利亚雷亚尔',
        'OGC Nice' => '尼斯',
        'AFC Bournemouth' => '伯恩茅斯',
        'CA Osasuna' => '奥萨苏纳',
        'Athletic Club' => '毕尔巴鄂竞技',
        'Bayer 04 Leverkusen' => '勒沃库森',
        'Inter Milan' => '国际米兰',
        'Juventus FC' => '尤文图斯',
        'Tottenham Hotspur FC' => '托特纳姆热刺',
        'Newcastle United FC' => '纽卡斯尔联',
        'AS Monaco' => '摩纳哥',
        'Olympique Lyonnais' => '里昂',
        'Olympique de Marseille' => '马赛',
        'Sevilla FC' => '塞维利亚',
        'Real Betis Balompié' => '皇家贝蒂斯',
        'Valencia CF' => '瓦伦西亚',
        'FC Porto' => '波尔图',
        'Sporting CP' => '葡萄牙体育',
        'SL Benfica' => '本菲卡',
        'Ajax Amsterdam' => '阿贾克斯',
        'Feyenoord Rotterdam' => '费耶诺德',
        'RB Leipzig' => '莱比锡红牛',
        'Bayer Leverkusen' => '勒沃库森',
        'VfL Wolfsburg' => '沃尔夫斯堡',
        'Eintracht Frankfurt' => '法兰克福',
        'AS Roma' => '罗马',
        'SSC Napoli' => '那不勒斯',
        'Lazio Roma' => '拉齐奥',
        'Atalanta BC' => '亚特兰大',
        'AC Omonia' => '奥莫尼亚',
        'AC Sparta Praha' => '布拉格斯巴达',
        'AEK Athens' => '雅典AEK',
        'AEK Larnaca FC' => 'AEK拉纳卡',
        'AIK Stockholm' => 'AIK索尔纳',
        'Casa Pia AC' => '卡萨皮亚',
        'Le Havre AC' => '勒阿弗尔',
        'Violette AC' => '紫罗兰',
        'Wolfsberger AC' => '沃尔夫斯贝格',
    ];

    /** 球员姓名中文映射（热门球员） */
    private static $player = [
        'Kylian Mbappe' => '姆巴佩',
        'Lionel Andrés Messi' => '梅西',
        'Erling Braut Haaland' => '哈兰德',
        'Jude Victor William Bellingham' => '贝林厄姆',
        'Harry Edward Kane' => '凯恩',
        'Masour Ousmane Dembele' => '登贝莱',
        'Mikel Oyarzabal' => '奥亚萨瓦尔',
        'Bradley Jean-Manuel Essolisa Barcola' => '巴尔科拉',
        'Ismaila Sarr' => '伊斯梅拉·萨尔',
        'José Vinicius' => '维尼修斯',
        'Lamine Yamal Yamal' => '亚马尔',
        'Ronaldo Cristiano Ronaldo' => 'C罗',
        'Julián Andrés Quinones' => '胡利安·基尼奥内斯',
        'Pedro Pedri' => '佩德里',
        'Michael Akpovie Olise' => '奥利塞',
        'Marcos Nicolás Senesi' => '塞内西',
        'Pedro Joao Neves' => '若昂·内维斯',
        'Vitor Vitinha' => '维蒂尼亚',
        'Désiré Nonka-Maho Doue' => '杜埃',
        'Declan Rice' => '赖斯',
        'Daniel Olmo' => '奥尔莫',
        'Bukayo Ayoyinka Saka' => '萨卡',
        'Victor Munoz' => '穆尼奥斯',
        'Unai Simon' => '乌奈·西蒙',
        'Nahuel Molina' => '莫利纳',
        'Alejandro Grimaldo' => '格里马尔多',
        'Alejandro Baena' => '巴埃纳',
        'Mikel Merino' => '梅里诺',
        'Jamal Musiala' => '穆西亚拉',
        'Florian Richard Wirtz' => '维尔茨',
        'William Alain André Gabriel Saliba' => '萨利巴',
        'Julián Alvarez' => '阿尔瓦雷斯',
        'Eric Garcia' => '埃里克·加西亚',
        'Lautaro Javier Martinez' => '劳塔罗·马丁内斯',
        'Rodrigo Hernandez' => '罗德里',
        'Neymar da Silva Santos Junior' => '内马尔',
        'Mohamed Salah' => '萨拉赫',
        'Kevin De Bruyne' => '德布劳内',
        'Luka Modric' => '莫德里奇',
        'Antoine Griezmann' => '格列兹曼',
        'Robert Lewandowski' => '莱万多夫斯基',
        'Virgil van Dijk' => '范迪克',
        'Alisson Becker' => '阿利松',
        'Thibaut Courtois' => '库尔图瓦',
        'Emiliano Martinez' => '埃米利亚诺·马丁内斯',
        'Phil Foden' => '福登',
        'Cole Palmer' => '帕尔默',
    ];

    /** 大洲中文 */
    public static function conf($code)
    {
        return isset(self::$conf[$code]) ? self::$conf[$code] : $code;
    }

    /** 自动翻译数据缓存 */
    private static $data = null;

    /** 加载自动翻译的俱乐部/球员数据 */
    private static function loadData()
    {
        if (self::$data === null) {
            $file = APP_ROOT . '/app/core/translate_data.json';
            if (file_exists($file)) {
                self::$data = json_decode(file_get_contents($file), true) ?: ['club' => [], 'player' => []];
            } else {
                self::$data = ['club' => [], 'player' => []];
            }
        }
        return self::$data;
    }

    /** 俱乐部中文（优先手工映射，其次自动翻译） */
    public static function club($name)
    {
        if (isset(self::$club[$name])) {
            return self::$club[$name];
        }
        $d = self::loadData();
        return isset($d['club'][$name]) ? $d['club'][$name] : $name;
    }

    /** 球员姓名中文（优先手工映射，其次自动翻译） */
    public static function player($name)
    {
        if (isset(self::$player[$name])) {
            return self::$player[$name];
        }
        $d = self::loadData();
        return isset($d['player'][$name]) ? $d['player'][$name] : $name;
    }

    /** 按中文关键词反查英文球员名（供搜索面板使用） */
    public static function matchingEnglishNames($keyword)
    {
        $keyword = trim((string)$keyword);
        if ($keyword === '') {
            return [];
        }
        $hits = [];
        foreach (self::$player as $en => $cn) {
            if (mb_strpos($cn, $keyword) !== false) {
                $hits[] = $en;
            }
        }
        $d = self::loadData();
        foreach ($d['player'] as $en => $cn) {
            if (is_string($cn) && mb_strpos($cn, $keyword) !== false) {
                $hits[] = $en;
            }
        }
        return array_values(array_unique($hits));
    }
}
