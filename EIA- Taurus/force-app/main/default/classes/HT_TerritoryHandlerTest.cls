@IsTest(IsParallel=false)
public class HT_TerritoryHandlerTest {
	@IsTest
	static void shouldTrackTerritory() {
		// given

		// we cannot create new territor models due to:
		// "Insert failed. First exception on row 0; first error: LIMIT_EXCEEDED,
		// Exceeded the maximum number of territory models per organization"
		Territory2Model territoryModel = [SELECT Id FROM Territory2Model LIMIT 1];

		Territory2Type territoryType = [SELECT Id FROM Territory2Type LIMIT 1];

		String originalDescription = GpCrmI_FakeDataGenerator.getRandomString(12);

		Territory2 territory = new Territory2();
		territory.Name = GpCrmI_FakeDataGenerator.getRandomString(12);
		territory.Description = originalDescription;
		territory.Territory2ModelId = territoryModel.Id;
		territory.DeveloperName = 'test_' + GpCrmI_FakeDataGenerator.getRandomString(12);
		territory.Territory2TypeId = territoryType.Id;
		insert territory;

		// when
		Test.startTest();
		String newDescriptionValue = GpCrmI_FakeDataGenerator.getRandomString(12);
		territory.Description = newDescriptionValue;
		update territory;
		Test.stopTest();

		// then
		List<HT_History_Tracker__c> tracks = [
			SELECT Id, Record_Id__c, Object_Name__c, Old_Value__c, New_Value__c, Field_Name__c
			FROM HT_History_Tracker__c
			WHERE Record_Id__c = :territory.Id
			ORDER BY Field_Name__c
		];
		System.assert(tracks.size() > 0, 'No history generated for territory update');
		HT_History_Tracker__c track = tracks.get(0);
		System.assertEquals('Territory2', track.Object_Name__c);
		System.assertEquals('Description', track.Field_Name__c);
		System.assertEquals(territory.Id, track.Record_Id__c);
		System.assertEquals(originalDescription, track.Old_Value__c);
		System.assertEquals(newDescriptionValue, track.New_Value__c);
	}

	@IsTest
	static void shouldTrackMultipleTerritories() {
		// given

		// we cannot create new territor models due to:
		// "Insert failed. First exception on row 0; first error: LIMIT_EXCEEDED,
		// Exceeded the maximum number of territory models per organization"
		Territory2Model territoryModel = [SELECT Id FROM Territory2Model LIMIT 1];

		Territory2Type territoryType = [SELECT Id FROM Territory2Type LIMIT 1];

		List<Territory2> records = new List<Territory2>();
		for (Integer i = 0; i < 200; i++) {
			Territory2 territory = new Territory2();
			territory.Name = GpCrmI_FakeDataGenerator.getRandomString(12);
			territory.Description = GpCrmI_FakeDataGenerator.getRandomString(12);
			territory.Territory2ModelId = territoryModel.Id;
			territory.DeveloperName = 'stress_' + GpCrmI_FakeDataGenerator.getRandomString(12);
			territory.Territory2TypeId = territoryType.Id;
			records.add(territory);
		}

		insert records;

		// when
		records = [SELECT Id, Description FROM Territory2];
		for (Territory2 territory : records) {
			territory.Description = GpCrmI_FakeDataGenerator.getRandomString(12);
		}
		Test.startTest();
		update records;
		Test.stopTest();

		// then
		List<HT_History_Tracker__c> tracks = [SELECT Id FROM HT_History_Tracker__c];
		System.assert(tracks.size() > 0, 'No history generated for territory update');
	}
}