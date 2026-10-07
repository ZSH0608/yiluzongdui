<?php
// Run with PHP 8+ and pdo_sqlite: php tests/match_analysis_test.php
// Tests run only in SQLite memory; no project MySQL writes.
define('APP_ROOT', dirname(__DIR__));
require APP_ROOT . '/app/core/Model.php';
require APP_ROOT . '/app/models/MatchAnalysisModel.php';
class AnalysisFixture extends MatchAnalysisModel
{
    public $snapshot;
    public function __construct($pdo, $snapshot) { self::$pdo = $pdo; $this->snapshot = $snapshot; }
    protected function loadSnapshot() { return $this->snapshot; }
}
function check($ok, $label) { if (!$ok) { throw new RuntimeException($label); } echo "PASS {$label}\n"; }
$pdo = new PDO('sqlite::memory:');
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$pdo->exec('CREATE TABLE nation (id INTEGER, name_cn TEXT);
CREATE TABLE match_group (id INTEGER, group_name TEXT);
CREATE TABLE `match` (id INTEGER, status INTEGER, stage TEXT, group_id INTEGER, home_nation_id INTEGER, away_nation_id INTEGER, home_score INTEGER, away_score INTEGER, match_time TEXT);
CREATE TABLE goal (match_id INTEGER, minute INTEGER, goal_type TEXT);
INSERT INTO nation VALUES (1,"甲"),(2,"乙");
INSERT INTO match_group VALUES (1,"A");
INSERT INTO `match` VALUES (1,2,"小组赛",1,1,2,2,1,"2026-06-11 19:00:00"),(2,2,"小组赛",1,1,2,0,0,"2026-06-12 19:00:00"),(3,0,"小组赛",1,1,2,0,0,"2026-06-13 19:00:00");');
$snapshot = ['source' => ['label' => 'test only', 'revision' => 'fixture'], 'matches' => [
    1 => ['date' => '2026-06-11', 'home' => 1, 'away' => 2, 'home_score' => 2, 'away_score' => 1,
        'teams' => [1 => ['shots' => 10, 'on_target' => 5], 2 => ['shots' => 0, 'on_target' => 0]]],
    2 => ['date' => '2026-06-12', 'home' => 1, 'away' => 2, 'home_score' => 0, 'away_score' => 0,
        'teams' => [1 => ['shots' => 2, 'on_target' => 2], 2 => ['shots' => 0, 'on_target' => 0]]],
]];
$model = new AnalysisFixture($pdo, $snapshot);
$a = $model->summarize('小组赛', 1);
check($a['matches'] === 2 && $a['matched'] === 2, 'exclude unfinished match; same scope');
check($a['teams'][0]['rate'] === 58.3, 'ratio of sums 7/12, not mean of percentages');
check($a['teams'][1]['rate'] === null, 'zero shots are missing rate, not zero percent');
foreach ([1,15,16,30,31,45,46,60,61,75,76,90,91,105,106,120,121] as $minute) {
    $pdo->exec("INSERT INTO goal VALUES (1,{$minute},'运动战')");
}
$pdo->exec("INSERT INTO goal VALUES (1,NULL,'运动战'),(1,0,'运动战'),(1,46,'乌龙'),(1,121,'点球大战')");
$a = $model->summarize();
check(array_column($a['bins'], 'value') === [2,2,2,3,2,2,2,2,1], 'minute bin boundaries and own goals');
check($a['unknown_minutes'] === 2 && $a['excluded_shootouts'] === 1, 'unknown minute and shootout handled separately');
check(array_sum(array_column($a['bins'], 'value')) + $a['unknown_minutes'] === $a['event_goals'], 'all eligible events accounted for');
check($model->summarize('决赛')['matches'] === 0, 'empty stage');
check($model->summarize('', 99)['matches'] === 0, 'empty group');
$model->snapshot['matches'][1]['home_score'] = 99;
check($model->summarize()['matched'] === 1, 'mismatching snapshot rejected');
$model->snapshot['matches'][2]['teams'][1]['on_target'] = 3;
$a = $model->summarize();
check($a['matched'] === 0 && $a['teams'][0]['rate'] === null, 'invalid shot counts rejected without invented zeros');
echo "All analysis checks passed.\n";
