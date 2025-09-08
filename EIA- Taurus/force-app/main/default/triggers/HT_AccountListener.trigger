trigger HT_AccountListener on Account(after update) {
	if (Trigger.isUpdate) {
		// only track when there is an update, do not track the creation
		HT_AccountHandler.track(Trigger.new, Trigger.oldmap);
	}

}