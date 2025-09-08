public without sharing class HT_TerritoryHandler {
	private static final String[] FIELDS_TO_TRACK = new List<String>{
		'Date_Stamp__c',
		'Sales_Executive_SE__c',
		'BDR__c',
		'Manager__c',
		'Territory_Id__c',
		'Description'
	};

	public static void track(List<Territory2> newTerritory, Map<Id, Territory2> oldTerritory) {
		List<HT_History_Tracker__c> tracks = new List<HT_History_Tracker__c>();
		for (Territory2 newT : newTerritory) {
			final Territory2 oldT = oldTerritory.get(newT.Id);
			for (String field : FIELDS_TO_TRACK) {
				Object oldValue = oldT.get(field);
				Object newValue = newT.get(field);
				if (oldValue != newValue) {
					HT_History_Tracker__c track = new HT_History_Tracker__c();
					track.Record_Id__c = oldT.Id;

					track.Object_Name__c = 'Territory2';
					String oldValueCurated = String.valueOf(oldValue);
					if (oldValue != null) {
						oldValueCurated = oldValueCurated.abbreviate(255);
					}
					track.Old_Value__c = oldValueCurated;
					String newValueCurated = String.valueOf(newValue);
					if (newValue != null) {
						newValueCurated = newValueCurated.abbreviate(255);
					}
					track.New_Value__c = newValueCurated;
					track.Field_Name__c = field;
					tracks.add(track);
				}
			}
		}

		String jsonTracks = JSON.serialize(tracks, true);
		insertTracks(jsonTracks);
	}

	// A future method needs to be implemented to mitigate the error:
	//   System.DmlException: Update failed. First exception on row 0 with id 0MIU70000002XhROAU; first error:
	//   CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY, HT_TerritoryListener: execution of AfterUpdate
	//   caused by: System.DmlException: Insert failed. First exception on row 0; first error:
	//   MIXED_DML_OPERATION, DML operation on setup object is not permitted after you have updated a
	//   non-setup object (or vice versa): HT_History_Tracker__c, original object: Territory2: []
	// As a consecuence, we cannot provide a list of objects to be inserted, that's why we are priving a serialized list as json
	// However, since this is a set up object, we do not expect a huge amount of records so this is manageable.
	@future
	private static void insertTracks(String jsonTracks) {
		List<HT_History_Tracker__c> tracks = (List<HT_History_Tracker__c>) JSON.deserialize(
			jsonTracks,
			List<HT_History_Tracker__c>.class
		);
		insert tracks;
	}
}