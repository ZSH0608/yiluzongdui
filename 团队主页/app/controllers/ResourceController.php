<?php
/**
 * 文件名: ResourceController.php
 * 功能  : 作业下载资源控制器
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class ResourceController extends Controller
{
    /** 作业下载（团队作业 + 个人作业） */
    public function index()
    {
        $resourceModel = new ResourceModel();
        $teamResources     = $resourceModel->getByType(1);
        $personalResources = $resourceModel->getByType(2);
        $this->render('front/resource/index', [
            'title'             => '作业下载',
            'teamResources'     => $teamResources,
            'personalResources' => $personalResources,
        ]);
    }
}
