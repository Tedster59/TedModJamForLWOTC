class OPTC_FixStatMarkUps extends X2DownloadableContentInfo config(UI);

var config array<name> ItemsToRemoveAim;

static event OnPostTemplatesCreated()
{
	local X2ItemTemplateManager ItemMgr;
	local int					i, j;
	local array<X2DataTemplate>	DiffVariants;
	local X2DataTemplate		DiffVariant;
	local X2EquipmentTemplate	EquipmentTemplate;

	ItemMgr = class'X2ItemTemplateManager'.static.GetItemTemplateManager();

	for (i = 0; i < default.ItemsToRemoveAimMarkup.Length; i++)
	{
		ItemMgr.FindDataTemplateAllDifficulties(default.ItemsToRemoveAimMarkup[i], DiffVariants);
		foreach DiffVariants(DiffVariant)
		{
			EquipmentTemplate = X2EquipmentTemplate(DiffVariant);
			if (EquipmentTemplate != none)
			{
				for (j = 0; j < EquipmentTemplate.UIStatMarkups.Length; j++)
				{
					if (EquipmentTemplate.UIStatMarkups[j].StatType == eStat_Offense)
					{
						EquipmentTemplate.UIStatMarkups[j].StatType = eStat_Invalid;
					}
				}
			}
		}
	}
}