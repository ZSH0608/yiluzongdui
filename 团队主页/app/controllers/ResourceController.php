<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）、何熹淳（2410721）、阳雨洁（2412806）、张哲宇（2412101）
 * This is the homework download page controller.
 */

class ResourceController extends Controller
{
    /** 作业下载（团队作业 + 每位组员的个人作业 + 后台发布的其他资源） */
    public function index()
    {
        $otherResources = [];
        $resourceModel = new ResourceModel();
        foreach ($resourceModel->findAll('1=1', [], 'id ASC') as $r) {
            if (preg_match('#^https?://#i', $r['file_path'])) {
                $otherResources[] = $r;
            } elseif ($this->resolveDataPath($r['file_path']) !== null) {
                $r['file_path'] = 'index.php?c=resource&a=file&id=' . (int)$r['id'];
                $otherResources[] = $r;
            }
        }
        $this->render('front/resource/index', [
            'title'          => '作业下载',
            'teamResources'  => TeamAssignment::all(),
            'personalGroups' => PersonalAssignment::grouped(),
            'otherResources' => $otherResources,
        ]);
    }

    /** 下载随项目提交的个人作业，只允许清单中存在的编号。 */
    public function personal($id = '')
    {
        $item = PersonalAssignment::find($id);
        if ($item === null || !$item['available']) {
            $this->notFound('作业不存在或暂未提交');
            return;
        }
        $this->sendFile($item['path'], $item['filename'], 'assignment-' . $item['id']);
    }

    /** 下载 data/team/ 下的团队作业 */
    public function team($id = '')
    {
        $item = TeamAssignment::find($id);
        if ($item === null || !$item['available']) {
            $this->notFound('团队作业暂未提交');
            return;
        }
        $this->sendFile($item['path'], $item['filename'], 'team-' . $item['id']);
    }

    /** 下载后台「资源管理」中登记的文件（路径必须位于 data/ 目录内） */
    public function file($id = 0)
    {
        $resourceModel = new ResourceModel();
        $r = $resourceModel->findById((int)$id);
        $path = $r ? $this->resolveDataPath($r['file_path']) : null;
        if ($path === null) {
            $this->notFound('资源文件不存在');
            return;
        }
        $this->sendFile($path, basename($path), 'resource-' . (int)$id);
    }

    /** 把 /data/xxx 形式的路径解析为真实文件，越出 data/ 目录则返回 null */
    private function resolveDataPath($filePath)
    {
        $dataRoot = realpath(APP_ROOT . '/data');
        $path = realpath(APP_ROOT . '/' . ltrim((string)$filePath, '/'));
        if ($dataRoot === false || $path === false || !is_file($path)) {
            return null;
        }
        return str_starts_with($path, $dataRoot . DIRECTORY_SEPARATOR) ? $path : null;
    }

    private function notFound($message)
    {
        http_response_code(404);
        echo $message;
    }

    private function sendFile($path, $filename, $asciiName)
    {
        if (!is_file($path) || !is_readable($path)) {
            $this->notFound('文件暂不可用');
            return;
        }
        $types = [
            'zip'  => 'application/zip',
            'pdf'  => 'application/pdf',
            'ppt'  => 'application/vnd.ms-powerpoint',
            'pptx' => 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
            'doc'  => 'application/msword',
            'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
            'md'   => 'text/markdown; charset=utf-8',
            'mp4'  => 'video/mp4',
        ];
        $ext = strtolower(pathinfo($filename, PATHINFO_EXTENSION));
        header('Content-Type: ' . ($types[$ext] ?? 'application/octet-stream'));
        header('Content-Length: ' . filesize($path));
        header('X-Content-Type-Options: nosniff');
        header('Content-Disposition: attachment; filename="' . $asciiName . '.' . $ext . '"; filename*=UTF-8\'\'' . rawurlencode($filename));
        if (session_status() === PHP_SESSION_ACTIVE) {
            session_write_close();
        }
        readfile($path);
    }
}
