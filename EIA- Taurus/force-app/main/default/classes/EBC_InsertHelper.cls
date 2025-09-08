public  class EBC_InsertHelper {
	@InvocableMethod(label='Insert Cloned Employer Burden Component' description='Insert a record and returns its data for forwarding')
	public static List<Id> insertClonedEbc(List<Employer_Burden_Component__c> ebcs){
		// output list, this will be populated and returned to the flow
		List<Id> insertedCloneIds = new List<Id>();
		Database.SaveResult[] results = Database.insert(ebcs, false);
		for(Database.SaveResult result : results){
			if(result.isSuccess()){
				insertedCloneIds.add(result.getId());
			}
			else{
				insertedCloneIds.add(null);
			}
		}	
		return insertedCloneIds;
	}
}