<?php
/**
 * 文件名: AdminTeamController.php
 * 功能  : 后台团队信息与成员管理
 * 团队  : 一路纵队
 * 作者  : 学号_姓名
 * 日期  : 2026-10-03
 * 版本  : v1.0
 */
class AdminTeamController extends AdminController
{
    /** 团队信息编辑 + 成员列表 */
    public function index()
    {
        $this->auth();
        $teamModel   = new TeamModel();
        $team        = $teamModel->findById(1);
        $memberModel = new MemberModel();
        $members     = $memberModel->getByTeam(1);
        $this->render('admin/team/index', ['title' => '团队管理', 'team' => $team, 'members' => $members], 'layouts/admin');
    }

    /** 保存团队信息 */
    public function update()
    {
        $this->auth();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $teamModel = new TeamModel();
            $teamModel->update([
                'team_name'  => trim($_POST['team_name'] ?? ''),
                'slogan'     => trim($_POST['slogan'] ?? ''),
                'description' => trim($_POST['description'] ?? ''),
                'founded_at' => trim($_POST['founded_at'] ?? '') ?: null,
            ], 'id = 1');
        }
        $this->redirect(View::url('adminTeam', 'index'));
    }

    /** 成员编辑（id=0 新增） */
    public function memberEdit($id = 0)
    {
        $this->auth();
        $memberModel = new MemberModel();
        $member = $id ? $memberModel->findById((int)$id) : null;
        $this->render('admin/team/memberForm', ['title' => $member ? '编辑成员' : '添加成员', 'member' => $member], 'layouts/admin');
    }

    /** 成员保存 */
    public function memberSave()
    {
        $this->auth();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $id = (int)($_POST['id'] ?? 0);
            $data = [
                'name'       => trim($_POST['name'] ?? ''),
                'student_id' => trim($_POST['student_id'] ?? ''),
                'role'       => trim($_POST['role'] ?? '队员'),
                'intro'      => trim($_POST['intro'] ?? ''),
                'email'      => trim($_POST['email'] ?? ''),
                'github'     => trim($_POST['github'] ?? ''),
                'order_no'   => (int)($_POST['order_no'] ?? 0),
            ];
            $memberModel = new MemberModel();
            if ($id) {
                $memberModel->update($data, 'id = ?', [$id]);
            } else {
                $data['team_id'] = 1;
                $data['created_at'] = date('Y-m-d H:i:s');
                $memberModel->insert($data);
            }
        }
        $this->redirect(View::url('adminTeam', 'index'));
    }

    /** 删除成员 */
    public function memberDelete($id = 0)
    {
        $this->auth();
        $memberModel = new MemberModel();
        $memberModel->delete('id = ?', [(int)$id]);
        $this->redirect(View::url('adminTeam', 'index'));
    }
}
