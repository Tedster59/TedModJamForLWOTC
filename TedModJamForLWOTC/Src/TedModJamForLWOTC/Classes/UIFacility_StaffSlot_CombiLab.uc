// Clicking a staff icon on the Avenger grid opens the slot's dropdown without checking whether it is locked.
// The combi mod maps the engineer icon to the first scientist slot while that slot is locked,
// which would let a scientist be staffed there without buying the upgrade.

class UIFacility_StaffSlot_CombiLab extends UIFacility_StaffSlot;

simulated function ShowDropDown()
{
	local XComGameState_StaffSlot SlotState;

	SlotState = XComGameState_StaffSlot(`XCOMHISTORY.GetGameStateForObjectID(StaffSlotRef.ObjectID));
	if (SlotState != none && SlotState.IsLocked())
	{
		return;
	}

	super.ShowDropDown();
}
