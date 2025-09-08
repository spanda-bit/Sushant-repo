trigger HT_TerritoryListener on Territory2(after update) {
	if (!Trigger.isUpdate) {
		return;
	}
	HT_TerritoryHandler.track(Trigger.new, Trigger.oldmap);
}