<?php
/**
 * Team: 一路纵队
 * Coding by 何熹淳（2410721）
 * This is the match analysis model for shooting accuracy and goal-time charts.
 */

class MatchAnalysisModel extends Model
{
    protected function loadSnapshot()
    {
        return json_decode(file_get_contents(APP_ROOT . '/data/analysis/shooting.json'), true, 512, JSON_THROW_ON_ERROR);
    }

    public function filters()
    {
        return [
            'stages' => $this->query("SELECT DISTINCT stage FROM `match` WHERE status = 2 ORDER BY stage"),
            'groups' => $this->query("SELECT id, group_name FROM match_group ORDER BY group_name"),
        ];
    }

    public function summarize($stage = '', $group = 0)
    {
        $where = 'm.status = 2';
        $params = [];
        if ($stage !== '') { $where .= ' AND m.stage = ?'; $params[] = $stage; }
        if ($group > 0) { $where .= ' AND m.group_id = ?'; $params[] = $group; }
        $matches = $this->query("SELECT m.*, h.name_cn AS home_name, a.name_cn AS away_name
            FROM `match` m JOIN nation h ON h.id = m.home_nation_id
            JOIN nation a ON a.id = m.away_nation_id WHERE {$where} ORDER BY m.id", $params);
        $snapshot = $this->loadSnapshot();
        $teams = [];
        $matched = 0;
        $scoreGoals = 0;
        foreach ($matches as $m) {
            $scoreGoals += (int)$m['home_score'] + (int)$m['away_score'];
            $source = $snapshot['matches'][(string)$m['id']] ?? null;
            // IDs alone are insufficient: reject a snapshot from a different tournament/version.
            $same = $source && $source['date'] === substr($m['match_time'], 0, 10)
                && (int)$source['home'] === (int)$m['home_nation_id']
                && (int)$source['away'] === (int)$m['away_nation_id']
                && (int)$source['home_score'] === (int)$m['home_score']
                && (int)$source['away_score'] === (int)$m['away_score'];
            $valid = $same;
            foreach (['home', 'away'] as $side) {
                $id = (int)$m[$side . '_nation_id'];
                $r = $source['teams'][(string)$id] ?? null;
                $valid = $valid && is_array($r) && is_int($r['shots'] ?? null)
                    && is_int($r['on_target'] ?? null) && $r['shots'] >= 0
                    && $r['on_target'] >= 0 && $r['on_target'] <= $r['shots'];
                if (!isset($teams[$id])) {
                    $teams[$id] = ['id' => $id, 'name' => $m[$side . '_name'], 'expected' => 0,
                        'played' => 0, 'shots' => 0, 'on_target' => 0, 'rate' => null];
                }
                $teams[$id]['expected']++;
            }
            if (!$valid) { continue; }
            $matched++;
            foreach (['home', 'away'] as $side) {
                $id = (int)$m[$side . '_nation_id'];
                $r = $source['teams'][(string)$id];
                $teams[$id]['played']++;
                $teams[$id]['shots'] += $r['shots'];
                $teams[$id]['on_target'] += $r['on_target'];
            }
        }
        foreach ($teams as &$team) {
            $team['rate'] = $team['shots'] > 0 ? round(100 * $team['on_target'] / $team['shots'], 1) : null;
        }
        unset($team);
        $teams = array_values($teams);
        usort($teams, function ($a, $b) {
            return (($b['rate'] ?? -1) <=> ($a['rate'] ?? -1)) ?: ($a['id'] <=> $b['id']);
        });

        // Integer minutes do NOT identify stoppage time versus extra time.
        $labels = ['1–15', '16–30', '31–45', '46–60', '61–75', '76–90', '91–105', '106–120', '121+'];
        $bins = array_map(function ($name) { return ['name' => $name, 'value' => 0]; }, $labels);
        $events = $this->query("SELECT g.minute, g.goal_type FROM goal g
            JOIN `match` m ON m.id = g.match_id WHERE {$where}", $params);
        $unknown = 0;
        $shootouts = 0;
        foreach ($events as $event) {
            if (in_array($event['goal_type'], ['点球大战', 'Penalty Shootout'], true)) { $shootouts++; continue; }
            $minute = $event['minute'];
            if ($minute === null || !preg_match('/^[0-9]+$/', (string)$minute) || (int)$minute < 1) { $unknown++; continue; }
            $index = min(8, (int)floor(((int)$minute - 1) / 15));
            $bins[$index]['value']++;
        }
        return [
            'teams' => $teams, 'bins' => $bins, 'matches' => count($matches),
            'matched' => $matched, 'score_goals' => $scoreGoals,
            'event_goals' => count($events) - $shootouts,
            'unknown_minutes' => $unknown, 'excluded_shootouts' => $shootouts,
            'source' => $snapshot['source'],
        ];
    }
}
