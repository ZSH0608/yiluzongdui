<?php
/**
 * Team: 一路纵队
 * Coding by 张哲宇（2412101）
 * This is the top scorers page controller.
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
