// Upgrade for the first scientist slot in the Combined Workshop and Laboratory.
// See OPTC_CombiWorkLab, which fills in the cost, power, upkeep and image.

class X2StrategyElement_CombiLabUpgrades extends X2StrategyElement;

static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Upgrades;

	Upgrades.AddItem(CreateResearchStationTemplate());

	return Upgrades;
}

static function X2DataTemplate CreateResearchStationTemplate()
{
	local X2FacilityUpgradeTemplate Template;

	`CREATE_X2TEMPLATE(class'X2FacilityUpgradeTemplate', Template, 'TedJam_Combi_ResearchStation');
	Template.PointsToComplete = 0;
	Template.MaxBuild = 1;
	Template.OnUpgradeAddedFn = UnlockOneScientistSlot;

	return Template;
}

static function UnlockOneScientistSlot(XComGameState NewGameState, XComGameState_FacilityUpgrade Upgrade, XComGameState_FacilityXCom Facility)
{
	local XComGameState_StaffSlot SlotState;
	local int i;

	for (i = 0; i < Facility.StaffSlots.Length; i++)
	{
		SlotState = XComGameState_StaffSlot(`XCOMHISTORY.GetGameStateForObjectID(Facility.StaffSlots[i].ObjectID));
		if (SlotState.IsLocked() && SlotState.IsScientistSlot())
		{
			SlotState = XComGameState_StaffSlot(NewGameState.ModifyStateObject(class'XComGameState_StaffSlot', SlotState.ObjectID));
			SlotState.UnlockSlot();
			return;
		}
	}
}
