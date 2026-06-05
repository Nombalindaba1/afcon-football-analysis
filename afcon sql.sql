SELECT * FROM football.afcon_2025_2026_dataset;
	CREATE TABLE afcon_matches  
    LIKE football.afcon_2025_2026_dataset;
    SELECT *
    FROM afcon_matches;
    
    INSERT afcon_matches 
    SELECT *
    FROM football.afcon_2025_2026_dataset;
    
CREATE TABLE `afcon_matches1` (
  `Date` text,
  `Team1` text,
  `Team2` text,
  `Score(Team1_Team2)` text,
  `FullTimeResult` text,
  `Venue` text,
  `City` text,
  `Attendance` int DEFAULT NULL,
  `Goal_ScorersTeam1` text,
  `Goal_ScorersTeam2` text,
  `Team1_Possessionpercentage` double DEFAULT NULL,
  `Team2_Possession_percentage` double DEFAULT NULL,
  `Team1_Shots_on_Goal` int DEFAULT NULL,
  `Team2_Shots_on_Goal` int DEFAULT NULL,
  `Team1_ShotAttempts` int DEFAULT NULL,
  `Team2_Attempts` int DEFAULT NULL,
  `Team1_YellowCards` int DEFAULT NULL,
  `Team2_YellowCards` int DEFAULT NULL,
  `Team1_CornerKicks` int DEFAULT NULL,
  `Team2_CornerKicks` int DEFAULT NULL,
  `Team1_Saves` int DEFAULT NULL,
  `Team2_Saves` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

 INSERT afcon_matches1 
    SELECT *
	FROM football.afcon_2025_2026_dataset;

select*
from afcon_matches1;

--- Total number of matches played
SELECT COUNT(*) AS total_matches 
FROM afcon_matches1;

SELECT DISTINCT Team1 AS team FROM afcon_matches1
UNION
SELECT DISTINCT Team2 FROM afcon_matches1
ORDER BY team;

--- ALL MATCHES AND FULLTIME RESULT 
SELECT Date, Team1, Team2, `Score(Team1_Team2)`, FullTimeResult
FROM afcon_matches1
ORDER BY Date;

--- TOP SCORING MATCHES (highest combined goals)

SELECT Date, Team1,Team2,`Score(Team1_Team2)`,
(CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1) AS UNSIGNED) +
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED)) AS total_goals,Venue,Attendance
FROM afcon_matches1
ORDER BY total_goals DESC
LIMIT 10;

-- HEAD-TO-HEAD: all direct matchups
SELECT LEAST(Team1, Team2) AS side_a, GREATEST(Team1, Team2) AS side_b,
COUNT(*) AS times_met, SUM(CASE WHEN (FullTimeResult = 'Team1' AND Team1 < Team2)
OR  (FullTimeResult = 'Team2' AND Team2 < Team1) THEN 1 ELSE 0 END) AS side_a_wins,
SUM(CASE WHEN (FullTimeResult = 'Team2' AND Team1 < Team2)
OR  (FullTimeResult = 'Team1' AND Team2 < Team1) THEN 1 ELSE 0 END) AS side_b_wins,
SUM(CASE WHEN FullTimeResult = 'Draw' THEN 1 ELSE 0 END) AS draws
FROM afcon_matches1
GROUP BY side_a, side_b
ORDER BY times_met DESC;
--- most saves per team
SELECT team,
SUM(saves) AS total_saves,
SUM(shots_faced) AS total_shots_faced,
ROUND(SUM(saves) * 100.0 / NULLIF(SUM(shots_faced), 0), 1) AS save_pct,
ROUND(AVG(saves), 2) AS avg_saves_per_match
FROM (
SELECT Team1 AS team, Team1_Saves AS saves, Team2_Shots_on_Goal AS shots_faced
FROM afcon_matches1
UNION ALL
SELECT Team2, Team2_Saves, Team1_Shots_on_Goal
FROM afcon_matches1) gk
GROUP BY team
ORDER BY save_pct DESC;
SELECT Venue, City,
COUNT(*) AS matches_hosted,
ROUND(AVG(Attendance), 0) AS avg_attendance,
MAX(Attendance) AS max_attendance,
ROUND(AVG(
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1) AS UNSIGNED) +
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED)), 2) AS avg_goals_per_match
FROM afcon_matches1
GROUP BY Venue, City
ORDER BY avg_attendance DESC;

-- do corners translate to goals?
   SELECT corner_bracket,
    COUNT(*) AS matches,
    ROUND(AVG(goals_scored), 2) AS avg_goals,
    ROUND(AVG(shots_on_goal), 2) AS avg_shots_on_goal
FROM (SELECT CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1) AS UNSIGNED) AS goals_scored,
Team1_Shots_on_Goal AS shots_on_goal,CASE
WHEN Team1_CornerKicks <= 2 THEN '0-2 corners'
WHEN Team1_CornerKicks <= 5 THEN '3-5 corners'
WHEN Team1_CornerKicks <= 8 THEN '6-8 corners'
ELSE '9+ corners' END AS corner_bracket
FROM afcon_matches1
UNION ALL
SELECT CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED),
Team2_Shots_on_Goal, CASE WHEN Team2_CornerKicks <= 2 THEN '0-2 corners'
 WHEN Team2_CornerKicks <= 5 THEN '3-5 corners' WHEN Team2_CornerKicks <= 8 THEN '6-8 corners'
ELSE '9+ corners' END
FROM afcon_matches1) ck
GROUP BY corner_bracket
ORDER BY corner_bracket;


-- CLEAN SHEETS PER TEAM
SELECT team,
COUNT(*) AS matches_played, SUM(CASE WHEN goals_conceded = 0 THEN 1 ELSE 0 END) AS clean_sheets,
ROUND(SUM(CASE WHEN goals_conceded = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS clean_sheet_pct
FROM (SELECT Team1 AS team,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED) AS goals_conceded
FROM afcon_matches1
UNION ALL
SELECT Team2,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1) AS UNSIGNED)
FROM afcon_matches1) cs
GROUP BY team
ORDER BY clean_sheets DESC;

--  Total number of matches played
SELECT COUNT(*) AS total_matches FROM afcon_matches1;

--  All unique teams that participated (as Team1)
SELECT DISTINCT Team1 AS team FROM afcon_matches1
UNION
SELECT DISTINCT Team2 FROM afcon_matches1
ORDER BY team;

--  All matches and their results
SELECT Date, Team1, Team2, `Score(Team1_Team2)`, FullTimeResult
FROM afcon_matches1
ORDER BY Date;

--  All matches played in a specific city
SELECT Date, Team1, Team2, `Score(Team1_Team2)`, City, Venue
FROM afcon_matches1
WHERE City = 'Abidjan'
ORDER BY Date;

--  Matches with highest attendance (Top 10)
SELECT Date, Team1, Team2, `Score(Team1_Team2)`, Venue, Attendance
FROM afcon_matches1
ORDER BY Attendance DESC
LIMIT 10;

--  Matches with lowest attendance
SELECT Date, Team1, Team2, `Score(Team1_Team2)`, Venue, Attendance
FROM afcon_matches1
ORDER BY Attendance ASC
LIMIT 10;

--  All draws
SELECT Date, Team1, Team2, `Score(Team1_Team2)`, Venue
FROM afcon_matches1
WHERE FullTimeResult = 'Draw';

--  Count of wins, draws, losses
SELECT FullTimeResult AS result, COUNT(*) AS count
FROM afcon_matches1
GROUP BY FullTimeResult;

--  Matches involving a specific team (e.g. Nigeria)
SELECT Date, Team1, Team2, `Score(Team1_Team2)`, FullTimeResult
FROM afcon_matches1
WHERE Team1 = 'Nigeria' OR Team2 = 'Nigeria'
ORDER BY Date;

--  All venues used in the tournament
SELECT DISTINCT Venue, City
FROM afcon_matches1
ORDER BY City;

--  How many matches per city
SELECT City, COUNT(*) AS matches_played
FROM afcon_matches1
GROUP BY City
ORDER BY matches_played DESC;

--  Average attendance across all matches
SELECT ROUND(AVG(Attendance), 0) AS avg_attendance
FROM afcon_matches1;

--  Matches where Team1 had more possession than Team2
SELECT Date, Team1, Team2, `Score(Team1_Team2)`,
       Team1_Possessionpercentage, Team2_Possession_percentage
FROM afcon_matches1
WHERE Team1_Possessionpercentage > Team2_Possession_percentage
ORDER BY Team1_Possessionpercentage DESC;

--  Total yellow cards in the tournament
SELECT
    SUM(Team1_YellowCards + Team2_YellowCards) AS total_yellow_cards,
    ROUND(AVG(Team1_YellowCards + Team2_YellowCards), 2) AS avg_per_match
FROM afcon_matches1;

--  Matches with zero yellow cards (clean discipline)
SELECT Date, Team1, Team2, `Score(Team1_Team2)`
FROM afcon_matches1
WHERE Team1_YellowCards = 0 AND Team2_YellowCards = 0;

--  Count of matches per venue
SELECT Venue, City, COUNT(*) AS matches_hosted
FROM afcon_matches1
GROUP BY Venue, City
ORDER BY matches_hosted DESC;

-- Matches where Team1 had more shots than Team2
SELECT Date, Team1, Team2,
       Team1_ShotAttempts, Team2_Attempts, `Score(Team1_Team2)`
FROM afcon_matches1
WHERE Team1_ShotAttempts > Team2_Attempts
ORDER BY Team1_ShotAttempts DESC;

--  Matches with no saves at all (both teams)
SELECT Date, Team1, Team2, `Score(Team1_Team2)`, Team1_Saves, Team2_Saves
FROM afcon_matches1
WHERE Team1_Saves = 0 AND Team2_Saves = 0;


-- Goals scored and conceded per team (home + away combined)
SELECT team,
SUM(goals_scored) AS total_goals_scored,
SUM(goals_conceded) AS total_goals_conceded,
SUM(goals_scored) - SUM(goals_conceded) AS goal_difference
FROM (
    SELECT Team1 AS team,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1)  AS UNSIGNED) AS goals_scored,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED) AS goals_conceded
FROM afcon_matches1
UNION ALL
SELECT Team2,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED),
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1)  AS UNSIGNED)
FROM afcon_matches1) g
GROUP BY team
ORDER BY total_goals_scored DESC;

--  Full league-style standings table
SELECT team,
COUNT(*) AS played,
SUM(CASE WHEN result = 'Win'  THEN 1 ELSE 0 END) AS wins,
SUM(CASE WHEN result = 'Draw' THEN 1 ELSE 0 END) AS draws,
SUM(CASE WHEN result = 'Loss' THEN 1 ELSE 0 END) AS losses,
SUM(goals_scored)                                  AS gf,
SUM(goals_conceded)                                AS ga,
SUM(goals_scored) - SUM(goals_conceded)            AS gd,
SUM(CASE WHEN result = 'Win'  THEN 3
WHEN result = 'Draw' THEN 1 ELSE 0 END)   AS points
FROM (SELECT Team1 AS team,
CASE WHEN FullTimeResult = 'Team1' THEN 'Win'
WHEN FullTimeResult = 'Draw'  THEN 'Draw' ELSE 'Loss' END AS result,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1)  AS UNSIGNED) AS goals_scored,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED) AS goals_conceded
FROM afcon_matches1
UNION ALL
SELECT Team2,
CASE WHEN FullTimeResult = 'Team2' THEN 'Win'
WHEN FullTimeResult = 'Draw'  THEN 'Draw' ELSE 'Loss' END,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED),
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1)  AS UNSIGNED)
FROM afcon_matches1) standings
GROUP BY team
ORDER BY points DESC, gd DESC, gf DESC;

--  Shot conversion rate per team
SELECT team,
SUM(shots_on_goal) AS shots_on_goal,
SUM(attempts) AS total_attempts,
SUM(goals)  AS goals_scored,
ROUND(SUM(goals) * 100.0 / NULLIF(SUM(shots_on_goal), 0), 1) AS conversion_pct,
ROUND(SUM(shots_on_goal) * 100.0 / NULLIF(SUM(attempts), 0), 1) AS on_target_pct
FROM (SELECT Team1 AS team,
Team1_Shots_on_Goal AS shots_on_goal,Team1_ShotAttempts  AS attempts,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1) AS UNSIGNED) AS goals
FROM afcon_matches1
UNION ALL
SELECT Team2,
Team2_Shots_on_Goal,Team2_Attempts,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED)
FROM afcon_matches1) s
GROUP BY team
ORDER BY conversion_pct DESC;

--  Goalkeeper save percentage per team
SELECT team,
SUM(saves)       AS total_saves,
SUM(shots_faced) AS shots_faced,
ROUND(SUM(saves) * 100.0 / NULLIF(SUM(shots_faced), 0), 1) AS save_pct
FROM ( SELECT Team1 AS team, Team1_Saves AS saves, Team2_Shots_on_Goal AS shots_faced
    FROM afcon_matches1
    UNION ALL
    SELECT Team2, Team2_Saves, Team1_Shots_on_Goal
    FROM afcon_matches1) gk
GROUP BY team
ORDER BY save_pct DESC;

-- Does more possession lead to winning? (possession vs outcome)
SELECT FullTimeResult,
ROUND(AVG(Team1_Possessionpercentage), 1) AS avg_team1_possession,
ROUND(AVG(Team2_Possession_percentage), 1) AS avg_team2_possession,
COUNT(*) AS matches
FROM afcon_matches1
GROUP BY FullTimeResult;

--  Average shots, corners, and cards by match result
SELECT FullTimeResult,
ROUND(AVG(Team1_ShotAttempts), 1)AS avg_team1_shots,
ROUND(AVG(Team2_Attempts), 1) AS avg_team2_shots,
ROUND(AVG(Team1_CornerKicks), 1)  AS avg_team1_corners,
ROUND(AVG(Team2_CornerKicks), 1) AS avg_team2_corners,
ROUND(AVG(Team1_YellowCards), 2) AS avg_team1_yellows,
ROUND(AVG(Team2_YellowCards), 2) AS avg_team2_yellows
FROM afcon_matches1
GROUP BY FullTimeResult;

--  Clean sheet count and percentage per team
SELECT team,
COUNT(*) AS matches_played,
SUM(CASE WHEN goals_conceded = 0 THEN 1 ELSE 0 END) AS clean_sheets,
ROUND(SUM(CASE WHEN goals_conceded = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS clean_sheet_pct
FROM (
SELECT Team1 AS team,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED) AS goals_conceded
FROM afcon_matches1
UNION ALL
SELECT Team2,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1) AS UNSIGNED)
FROM afcon_matches1) c
GROUP BY team
ORDER BY clean_sheets DESC;

--  Most disciplined vs most carded teams
SELECT team,
SUM(yellow_cards) AS total_yellows,
COUNT(*)  AS matches_played,
ROUND(AVG(yellow_cards), 2)    AS avg_yellows_per_match,
MAX(yellow_cards)    AS worst_single_match
FROM (
SELECT Team1 AS team, Team1_YellowCards AS yellow_cards FROM afcon_matches1
UNION ALL
SELECT Team2, Team2_YellowCards FROM afcon_matches1) d
GROUP BY team
ORDER BY total_yellows DESC;

-- Corner kicks per team and how many led to goals
SELECT team,SUM(corners)AS total_corners,
SUM(goals)AS total_goals,
ROUND(SUM(goals) / NULLIF(SUM(corners), 0), 3) AS goals_per_corner
FROM (
SELECT Team1 AS team, Team1_CornerKicks AS corners,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1) AS UNSIGNED) AS goals
FROM afcon_matches1
UNION ALL
SELECT Team2, Team2_CornerKicks,
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED)
FROM afcon_matches1) ck
GROUP BY team
ORDER BY goals_per_corner DESC;


-- Most disciplined vs most carded teams
SELECT team,
SUM(yellow_cards)  AS total_yellows,
COUNT(*)  AS matches_played,
ROUND(AVG(yellow_cards), 2)   AS avg_yellows_per_match,
MAX(yellow_cards)   AS worst_single_match
FROM (SELECT Team1 AS team, Team1_YellowCards AS yellow_cards FROM afcon_matches1
UNION ALL
SELECT Team2, Team2_YellowCards FROM afcon_matches1) d
GROUP BY team
ORDER BY total_yellows DESC;

-- Matches decided by exactly 1 goal (closest finishes)
SELECT Date, Team1, Team2, `Score(Team1_Team2)`, Venue, Attendance,
ABS( CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', 1)  AS UNSIGNED) -
CAST(SUBSTRING_INDEX(`Score(Team1_Team2)`, '-', -1) AS UNSIGNED)) AS goal_margin
FROM afcon_matches1
HAVING goal_margin = 1
ORDER BY Attendance DESC;
