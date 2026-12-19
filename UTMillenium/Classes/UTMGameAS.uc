//=============================================================================
// UTMGameAS - Assault, UT Millennium style: one match, then back to the menu.
//=============================================================================
class UTMGameAS extends Assault;

var UTMCore Core;

// The second half is a fresh map load, so UTMCore would pick the player's team
// and the team factions again (a random team for characters without a
// faction). Remember them from the first half: the player keeps their color
// and the teams just swap attack and defense, like in the original game.
var config int SavedHumanTeam;
var config int SavedTeamFaction[2];

event InitGame(string Options, out string Error)
{
	Super.InitGame(Options, Error);
	Core = class'UTMCore'.static.Install(self, Options);
	if ( bDefenseSet && Core != None && SavedHumanTeam >= 0 && SavedHumanTeam <= 1 )
	{
		Core.HumanTeamWanted = SavedHumanTeam;
		Core.TeamFaction[0] = SavedTeamFaction[0];
		Core.TeamFaction[1] = SavedTeamFaction[1];
		Log("UTM Assault second half: player stays on team "$SavedHumanTeam);
	}
}

function PostBeginPlay()
{
	Super.PostBeginPlay();
	if ( Core != None )
		Core.SetupMatch();
}

function Bot SpawnBot(out NavigationPoint StartSpot)
{
	return Core.SpawnBot(StartSpot);
}

function bool SetEndCams(string Reason)
{
	local bool bResult;

	bResult = Super.SetEndCams(Reason);
	// Only the second half decides the match
	if ( bResult && bDefenseSet && Core != None && Core.FindHuman() != None )
	{
		if ( bAssaultWon )
			Core.RecordResult(Core.Human.PlayerReplicationInfo.Team == Attacker.TeamIndex, false);
		else if ( bTiePartOne )
			Core.RecordResult(false, true);
		else
			Core.RecordResult(Core.Human.PlayerReplicationInfo.Team == Defender.TeamIndex, false);
	}
	return bResult;
}

function RestartGame()
{
	if ( bDontRestart )
		return;
	if ( !bGameEnded || (EndTime > Level.TimeSeconds) )
		return;
	if ( !bDefenseSet )
	{
		// first half done: swap sides and play the second half
		// (same teams and colors, Super saves the config)
		if ( Core != None )
		{
			SavedHumanTeam = Core.HumanTeamWanted;
			SavedTeamFaction[0] = Core.TeamFaction[0];
			SavedTeamFaction[1] = Core.TeamFaction[1];
		}
		else
			SavedHumanTeam = -1;
		Super.RestartGame();
		return;
	}
	ResetGame();
	Core.ReturnToMenu();
}

function bool ChangeTeam(Pawn Other, int NewTeam)
{
	if ( Core != None )
		NewTeam = Core.TeamFor(Other, NewTeam);
	return Super.ChangeTeam(Other, NewTeam);
}

defaultproperties
{
	GameName="UT Millennium Assault"
	SavedHumanTeam=-1
}
