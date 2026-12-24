// Corrects the grid icon tooltips for the Combined Workshop and Laboratory while its first scientist slot is locked.

class X2EventListener_CombiLab extends X2EventListener;

static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(CreateGridSlotIndexListener());

	return Templates;
}

static function CHEventListenerTemplate CreateGridSlotIndexListener()
{
	local CHEventListenerTemplate Template;

	`CREATE_X2TEMPLATE(class'CHEventListenerTemplate', Template, 'TedJamCombiLabGridSlotIndex');
	// The combi mod's own listener has priority 49, and this has to run after it
	Template.AddCHEvent('OverrideGridSlotIndex', OnOverrideGridSlotIndex, ELD_Immediate, 40);
	Template.RegisterInStrategy = true;

	return Template;
}

// Slot order is scientist 1, scientist 2, engineer 1, engineer 2. With no scientist slot open, the icons
// are just the engineers, but the combi mod maps icon 0 -> slot 0 and icon 1 -> slot 2.
static function EventListenerReturn OnOverrideGridSlotIndex(Object EventData, Object EventSource, XComGameState GameState, Name Event, Object CallbackData)
{
	local XComGameState_FacilityXCom Facility;
	local XComGameState_StaffSlot SlotState;
	local XComLWTuple Tuple;

	Tuple = XComLWTuple(EventData);
	Facility = XComGameState_FacilityXCom(EventSource);

	if (Tuple == none || Facility == none || Facility.GetMyTemplateName() != 'CombiWorkLab')
	{
		return ELR_NoInterrupt;
	}

	SlotState = Facility.GetStaffSlot(0);
	if (SlotState != none && SlotState.IsLocked() && SlotState.IsScientistSlot())
	{
		Tuple.Data[1].i = (Tuple.Data[1].i == 0) ? 2 : 3;
	}

	return ELR_NoInterrupt;
}
