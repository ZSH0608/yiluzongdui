<?php
/**
 * Team: 一路纵队
 * Coding by 张书晗（2413157）
 * This is the team introduction and member detail controller.
 */

class TeamController extends Controller
{
    /** 团队介绍 + 成员列表 */
    public function index()
    {
        $teamModel   = new TeamModel();
        $team        = $teamModel->findById(1);
        $memberModel = new MemberModel();
        $members     = $memberModel->getByTeam(1);

        $this->render('front/team/index', [
            'title'   => '团队介绍',
            'team'    => $team,
            'members' => $members,
        ]);
    }

    /** 成员详情 */
    public function detail($id = 0)
    {
        $memberModel = new MemberModel();
        $member      = $memberModel->findById((int)$id);
        if (!$member) {
            $this->redirect(View::url('team', 'index'));
        }
        $this->render('front/team/detail', [
            'title'  => $member['name'],
            'member' => $member,
        ]);
    }
}
