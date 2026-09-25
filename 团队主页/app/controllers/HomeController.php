<?php
/**
 * 文件名: HomeController.php
 * 功能  : 首页控制器示例（MVC 的 C 层）
 * 团队  : 一路纵队
 * 日期  : 2026-09-25
 * 版本  : v1.0
 * 说明  : 演示控制器如何渲染视图，团队成员可参考此文件编写各自模块
 */

class HomeController extends Controller
{
    /**
     * 默认首页动作
     * 访问地址: index.php?c=home&a=index 或 index.php（默认路由）
     */
    public function index()
    {
        // 这里可以调用 Model 层查询数据，例如：
        // $teamModel = new TeamModel();
        // $members = $teamModel->findAll();

        $this->render('front/home/index', [
            'title'   => '一路纵队 - 团队主页',
            'welcome' => '欢迎来到一路纵队团队主页',
        ]);
    }
}
