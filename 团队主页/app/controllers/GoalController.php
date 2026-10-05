<?php
/**
 * 文件名: GoalController.php
 * 功能  : 射手榜控制器（TOP10 展示 / TOP50 数据）
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class GoalController extends Controller
{
    /** 射手榜 */
    public function index()
    {
        $limit = (int)($_GET['top'] ?? 10);
        $limit = in_array($limit, [10, 50], true) ? $limit : 10;

        $goalModel = new GoalModel();
        $scorers   = $goalModel->getTopScorers($limit);
        $totalGoals = $goalModel->getTotalGoals();

        $this->render('front/goal/index', [
            'title'      => '射手榜',
            'scorers'    => $scorers,
            'limit'      => $limit,
            'totalGoals' => $totalGoals,
        ]);
    }
}
