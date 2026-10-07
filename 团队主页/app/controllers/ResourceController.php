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
        $personalResources = array_merge($personalResources, PersonalAssignment::all());
        $this->render('front/resource/index', [
            'title'             => '作业下载',
            'teamResources'     => $teamResources,
            'personalResources' => $personalResources,
        ]);
    }

    /** 下载随项目提交的个人作业，只允许清单中存在的编号。 */
    public function personal($id = '')
    {
        $item = PersonalAssignment::find($id);
        if ($item === null) {
            http_response_code(404);
            echo '作业不存在';
            return;
        }
        $path = APP_ROOT . '/data/personal/' . $item['filename'];
        if (!is_file($path) || !is_readable($path)) {
            http_response_code(404);
            echo '作业文件暂不可用';
            return;
        }
        header('Content-Type: application/zip');
        header('Content-Length: ' . filesize($path));
        header('X-Content-Type-Options: nosniff');
        header('Content-Disposition: attachment; filename="assignment-' . $item['id'] . '.zip"; filename*=UTF-8\'\'' . rawurlencode($item['filename']));
        if (session_status() === PHP_SESSION_ACTIVE) {
            session_write_close();
        }
        readfile($path);
    }
}
