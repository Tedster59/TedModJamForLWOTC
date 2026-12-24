// Combined Workshop and Laboratory (2810861938)
// Locks both scientist slots at start and puts each one on its own upgrade:
//   TedJam_Combi_ResearchStation    (ours)      -> first scientist slot
//   Combi_AdditionalResearchStation (combi mod) -> second scientist slot, requires ours
// The order matters: the combi mod's grid icon code treats its own upgrade as "both slots open".

class OPTC_CombiWorkLab extends X2DownloadableContentInfo;

static event OnPostTemplatesCreated()
{
	local X2StrategyElementTemplateManager StratMgr;

	StratMgr = class'X2StrategyElementTemplateManager'.static.GetStrategyElementTemplateManager();

	// Do nothing if the combi mod isn't installed
	if (X2FacilityTemplate(StratMgr.FindStrategyElementTemplate('CombiWorkLab')) == none)
	{
		return;
	}

	PatchFacility(StratMgr);
	PatchUpgrades(StratMgr);
	PatchStaffSlot(StratMgr);
}

static function PatchFacility(X2StrategyElementTemplateManager StratMgr)
{
	local X2FacilityTemplate    Template;
	local array<X2DataTemplate> DifficultyVariants;
	local X2DataTemplate        DifficultyVariant;
	local int                   i;

	StratMgr.FindDataTemplateAllDifficulties('CombiWorkLab', DifficultyVariants);

	foreach DifficultyVariants(DifficultyVariant)
	{
		Template = X2FacilityTemplate(DifficultyVariant);
		if (Template != none)
		{
			for (i = 0; i < Template.StaffSlotDefs.Length; i++)
			{
				if (Template.StaffSlotDefs[i].StaffSlotTemplateName == 'LaboratoryStaffSlot')
				{
					Template.StaffSlotDefs[i].bStartsLocked = true;
				}
			}
			Template.Upgrades.InsertItem(0, 'TedJam_Combi_ResearchStation');
		}
	}
}

static function PatchUpgrades(X2StrategyElementTemplateManager StratMgr)
{
	local X2FacilityUpgradeTemplate Template, BaseTemplate;
	local array<X2DataTemplate>     DifficultyVariants;
	local X2DataTemplate            DifficultyVariant;

	BaseTemplate = X2FacilityUpgradeTemplate(StratMgr.FindStrategyElementTemplate('Combi_AdditionalResearchStation'));
	if (BaseTemplate == none)
	{
		return;
	}

	// First slot: same cost, power and upkeep as the combi mod's upgrade, so both follow XComCombiWorkLab.ini
	StratMgr.FindDataTemplateAllDifficulties('TedJam_Combi_ResearchStation', DifficultyVariants);
	foreach DifficultyVariants(DifficultyVariant)
	{
		Template = X2FacilityUpgradeTemplate(DifficultyVariant);
		if (Template != none)
		{
			Template.strImage = BaseTemplate.strImage;
			Template.iPower = BaseTemplate.iPower;
			Template.UpkeepCost = BaseTemplate.UpkeepCost;
			Template.Cost = BaseTemplate.Cost;
		}
	}

	// Second slot: stop it unlocking every scientist slot, and require the first upgrade
	StratMgr.FindDataTemplateAllDifficulties('Combi_AdditionalResearchStation', DifficultyVariants);
	foreach DifficultyVariants(DifficultyVariant)
	{
		Template = X2FacilityUpgradeTemplate(DifficultyVariant);
		if (Template != none)
		{
			Template.OnUpgradeAddedFn = class'X2StrategyElement_CombiLabUpgrades'.static.UnlockOneScientistSlot;
			Template.Requirements.RequiredUpgrades.AddItem('TedJam_Combi_ResearchStation');
			Template.Requirements.bVisibleIfUpgradesNotMet = true;
		}
	}
}

static function PatchStaffSlot(X2StrategyElementTemplateManager StratMgr)
{
	local X2StaffSlotTemplate   Template;
	local array<X2DataTemplate> DifficultyVariants;
	local X2DataTemplate        DifficultyVariant;

	StratMgr.FindDataTemplateAllDifficulties('LaboratoryStaffSlot', DifficultyVariants);
	foreach DifficultyVariants(DifficultyVariant)
	{
		Template = X2StaffSlotTemplate(DifficultyVariant);

		// Leave it alone if another mod has set its own UI class
		if (Template != none && Template.UIStaffSlotClass == class'UIFacility_StaffSlot')
		{
			Template.UIStaffSlotClass = class'UIFacility_StaffSlot_CombiLab';
		}
	}
}
