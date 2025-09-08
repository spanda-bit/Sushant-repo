public class EBCTriggerHandler {
	
	
	// public static void handleUpdateButtonOnEBC(List<Employer_Burden_Component__c> ebcs){
	// 	// clone the EBC, the method will also populate the prior ebc field and clear some fields
	// 	List<Employer_Burden_Component__c> clones = cloneEBC(ebcs);
	// 	Set<Id> insertedCloneIds = new Set<Id>();
	// 	// insert the cloned EBC and collect the record id
	// 	try{
	// 		Database.SaveResult results = Database.insert(clones, false);
	// 		for(Database.SaveResult result : results){
	// 			if(result.isSuccess()){
	// 				Id clonedEbcId = result.getId();
	// 				insertedCloneIds.add(clonedEbcId);
	// 			}
	// 			else{
	// 				// error handling
	// 				for(Database.Error err : result.getErrors()) {
	// 					System.debug('The following error has occurred.');                    
	// 					System.debug(err.getStatusCode() + ': ' + err.getMessage());
	// 					System.debug('Fields that affected this error: ' + err.getFields());
	// 				}
	// 			}
	// 		}
			
	// 	}
	// 	catch (Exception e){
	// 		// error handling
	// 		System.debug(e.getMessage());
	// 	}
	// }   
	
	// @InvocableMethod(label='Clone Employer Burden Component' description='Returns a clone of the passed Employer Burden Component')
	// public static List<Employer_Burden_Component__c> cloneEBC(List<Employer_Burden_Component__c> ebcs){
	// 	List<Employer_Burden_Component__c> clones = new List<Employer_Burden_Component__c>();
	// 	for(Employer_Burden_Component__c ebc : ebcs){
	// 		Employer_Burden_Component__c clonedEbc = ebc.clone(false,false,false,false);
	// 		clonedEbc.Prior_Employer_Burden_Component_Record__c = ebc.Id;
	// 		clonedEbc.Effective_Date__c = null;
	// 		clonedEbc.Expiry_Date__c = null;
	// 		clonedEbc.Discontinued__c = false;
	// 		clonedEbc.Approval_Status__c = null;
	// 		clones.add(clonedEbc);
	// 	}
	// 	return clones;
	// }

	@InvocableMethod(label='Clone Employer Burden Component v1' description='Returns a clone of the passed Employer Burden Component')
	public static List<Employer_Burden_Component__c> cloneEBC(List<String> ebcIds){
		// output list, this will be populated and returned to the flow
		List<Employer_Burden_Component__c> clones = new List<Employer_Burden_Component__c>();
		// making a query that queries all fields for the employer burden components
		// we expect there to only be one EBC at a time, but flow actions need to be written for bulkification, so we are assuming a list of EBC Ids passed from the flow, not a single id
		String query = makeCloningQuery(ebcIds);
		// run the query and map the results to their id
		Map<Id, Employer_Burden_Component__c> originals = new Map<Id, Employer_Burden_Component__c>((Employer_Burden_Component__c[])Database.query(query));
		System.debug(originals);
		// for flow bulkification, the returned list must be in the same order as the passed list
		// => looping through the passed Ids and finding the related original, cloning it and adding it to the output list in the right position
		for(String originalId  : ebcIds){
			Employer_Burden_Component__c original = originals.get(originalId);
			Employer_Burden_Component__c clone = original.clone(false,false,false,false);
			clone.Prior_Employer_Burden_Component_Record__c = originalId;
			clone.Effective_Date__c = null;
			clone.Expiry_Date__c = null;
			clone.Discontinued__c = false;
			clone.Approval_Status__c = null;
			clones.add(clone);
		}
		System.debug(clones);
		return clones;
	}
	
	private static List<String> getObjectFieldNames(){
		Schema.SObjectType targetType = Schema.getGlobalDescribe().get('Employer_Burden_Component__c');
		Map<String, Schema.SObjectField> fieldMap = targetType.getDescribe().fields.getMap();
		List<String> fieldApiNames = new List<String>();
		for (Schema.SObjectField field : fieldMap.values()) {
			fieldApiNames.add(field.getDescribe().getName());
		}
		return fieldApiNames;
	}

	@TestVisible
	private static String makeCloningQuery(List<String> ebcIds){
		List<String> fieldApiNames = getObjectFieldNames();
		String query = 'SELECT ';
		for(String fieldName : fieldApiNames){
			query += fieldName +', ';
		}
		query = query.removeEnd(', ');
		query += ' FROM Employer_Burden_Component__c WHERE Id IN (';
		for(String ebcId : ebcIds){
			query+= '\''+EbcId+'\', ';
		}
		query = query.removeEnd(', ');
		query+= ')';
		System.debug(query);
		return query;
	}
}