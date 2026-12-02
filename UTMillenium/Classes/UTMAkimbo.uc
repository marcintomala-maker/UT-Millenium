//=============================================================================
// UTMAkimbo - everyone starts with dual Enforcers and full ammo.
// Does what picking up a second Enforcer does in the original game.
//=============================================================================
class UTMAkimbo extends Mutator;

function ModifyPlayer(Pawn Other)
{
	Super.ModifyPlayer(Other);
	MakeAkimbo(Other);
}

function MakeAkimbo(Pawn P)
{
	local Enforcer E;
	local Inventory Copy;

	if ( P == None || P.Health <= 0 )
		return;
	E = Enforcer(P.FindInventoryType(class'Enforcer'));
	if ( E == None )
		return;      // e.g. a weapon arena took the Enforcer away
	if ( E.SlaveEnforcer == None )
	{
		Copy = Spawn(class'Enforcer', P);
		if ( Copy == None )
			return;
		Copy.BecomeItem();
		E.ItemName = E.DoubleName;
		E.SlaveEnforcer = Enforcer(Copy);
		E.SetTwoHands();
		E.AIRating = 0.4;
		E.SlaveEnforcer.SetUpSlave(P.Weapon == E);
		E.SlaveEnforcer.SetDisplayProperties(E.Style, E.Texture, E.bUnlit, E.bMeshEnviromap);
		E.SetTwoHands();
	}
	if ( E.AmmoType != None )
		E.AmmoType.AmmoAmount = E.AmmoType.MaxAmmo;
}
