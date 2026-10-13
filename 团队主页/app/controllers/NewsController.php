<?php
/**
 * 文件名: NewsController.php
 * 功能  : 资讯控制器（列表/详情 + 评论）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class NewsController extends Controller
{
    /** 资讯列表 */
    public function index()
    {
        $page     = max(1, (int)($_GET['page'] ?? 1));
        $category = trim($_GET['category'] ?? '');
        $newsModel = new NewsModel();
        $news = $newsModel->getPublished($page, 10, $total, $category);

        $nations = (new NationModel())->getAllWithGroup();
        $players = [];
        foreach ($news as $article) {
            if ($article['category'] === '球星') {
                $players = (new PlayerModel())->getAllWithNation(1, 2000, $playerTotal);
                break;
            }
        }

        foreach ($news as &$article) {
            $article['visual'] = ['type' => $article['category'], 'image' => '', 'alt' => ''];
            if ($article['category'] === '球队') {
                foreach ($nations as $nation) {
                    if (mb_strpos($article['title'], $nation['name_cn']) !== false) {
                        $article['visual']['image'] = View::flagSrc($nation['flag'], $nation['name_cn']);
                        $article['visual']['alt'] = $nation['name_cn'] . '国旗';
                        break;
                    }
                }
            } elseif ($article['category'] === '球星') {
                foreach ($players as $player) {
                    $translatedName = Translate::player($player['name']);
                    if (
                        mb_strpos($article['title'], $translatedName) !== false
                        || mb_strpos($article['title'], $player['name']) !== false
                    ) {
                        $article['visual']['image'] = View::playerAvatar($player['id']);
                        $article['visual']['alt'] = $translatedName . '球员形象';
                        break;
                    }
                }
            }
        }
        unset($article);

        $this->render('front/news/index', [
            'title'    => '资讯',
            'news'     => $news,
            'page'     => $page,
            'total'    => $total,
            'category' => $category,
        ]);
    }

    /** 资讯详情 + 评论 */
    public function detail($id = 0)
    {
        $newsModel = new NewsModel();
        $news = $newsModel->findById((int)$id);
        if (!$news || $news['status'] != 1) {
            $this->redirect(View::url('news', 'index'));
        }
        $newsModel->incrementView((int)$id);
        $commentModel = new CommentModel();
        $comments = $commentModel->getByNews((int)$id);
        $this->render('front/news/detail', [
            'title'    => $news['title'],
            'news'     => $news,
            'comments' => $comments,
        ]);
    }
}
