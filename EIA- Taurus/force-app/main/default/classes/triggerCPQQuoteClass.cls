/* 

Written by Tony Clinton

tested in testTriggerCPQQuoteClass


*/
  
public class triggerCPQQuoteClass implements objectTriggerHandler.ITriggerEntry
{	
	 
	List <Pricing_tier__c> allTiers = new List <Pricing_tier__c>();
	List<String> lstFieldNames = new List<String>();
	List<SBQQ__Quote__c> untickResetQuotes = new List<SBQQ__Quote__c>();

/*---------------------------------------------------------------------------------------------------
    Main Entry 
----------------------------------------------------------------------------------------------------*/	
    
    
	public void MainEntry (String TriggerObject, Boolean isBefore, Boolean isDelete, Boolean isAfter
	   , Boolean isInsert, Boolean isUpdate, Boolean isExecuting,
	    List<SObject> newList, Map<Id, SObject> newMap, List<SObject> oldList, Map<Id, SObject> oldMap){

		if(isInsert && isAfter){
			buildTiers(newList);
			//expectedNumberOfProfessionalsUpdated(newList, oldList);//
		}
		else if(isUpdate && isAfter){
			checkIfTiersNeeded(newList, oldList);
		}

		
		
    }
/*--------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------*/
	
	public void checkIfTiersNeeded (list <SBQQ__Quote__c> newList, list <SBQQ__Quote__c> oldList){

		List <SBQQ__Quote__c> tiersNeeded = new List <SBQQ__Quote__c>();
		//Set <SBQQ__Quote__c> recalcNeeded = new Set <SBQQ__Quote__c>();

		//Check if any of the updated Quotes meet the criteria to have tiers built
		//If any are found, add them to a list and pass that list to buildTiers
		for(Integer x = 0;x<newList.size();x++){
			if(newlist[x].Reset_Tiers__c == TRUE || 
			(newlist[x].Pricing_Model__c == 'Global Tiered Enterprise' 
			&& newlist[x].Pricing_Model__c != oldlist[x].Pricing_Model__c)){
				tiersNeeded.add(newlist[x]);
			}
			//if(newlist[x].Expected_No_of_Professionals__c != oldlist[x].Expected_No_of_Professionals__c){
				//recalcNeeded.add(newlist[x]);
			//}
		}
		
		if(tiersNeeded.size()>0){
			buildTiers(tiersNeeded);
		}

		//if(recalcNeeded.size()>0){
			//expectedNumberOfProfessionalsUpdated(recalcNeeded);
		//}
		//I think expectedNumberOfProfessionalsUpdated should be in before context actually...

	}

/*--------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------*/
	
	public void buildTiers (List <SBQQ__Quote__c> theQuotes){

		//Instantiate a set of IDs to hold the Account ID of all 
		//'Global tiered Enterprise' quotes
		Set<Id> accountIDs = new Set<Id>();

		List<SBQQ__Quote__c> quotes = new List<SBQQ__Quote__c>();
		quotes.addAll(theQuotes);

		//Iterate through all quotes passed in, remove any that are not 'Global tiered Enterprise'
		//Add the Account ID of the others to the accountIDs list instantiated above
		for (Integer x = (quotes.size()-1) ; x>= 0 ; x--){
			if(quotes[x].Pricing_Model__c != 'Global Tiered Enterprise'){
				quotes.remove(x);
			}
			else{
				accountIDs.add(quotes[x].SBQQ__Account__c);
			}
		}
		system.debug('After checking Pricing Model and collecting Acc IDs - quotes list size = '+quotes.size());
		system.debug('After checking Pricing Model and collecting Acc IDs - accountIDs list size = '+accountIDs.size());

		//Only proceed if there are still quotes remaining in the list
		if(quotes.size()>0){

			//Instantiate a list for all the Pricing Tier records related to the remaining quotes
			List<Pricing_tier__c> tiers = new List<Pricing_tier__c>();

			//Instantiate a list of quotes which are being reset
			List <SBQQ__Quote__c> resetQuotes = new List <SBQQ__Quote__c>();

			//Instantiate a list of quotes which are not being reset
			List <SBQQ__Quote__c> regularQuotes = new List <SBQQ__Quote__c>();

			//Iterate through all quotes passed in and add those which have 
			//Reset_tiers__c = TRUE into the reset tiers quote list
			//and those which have Reset_tiers__c = FLASE into the other regular quote list

			for(SBQQ__Quote__c quote : quotes){
				if(quote.Reset_tiers__c == TRUE){
					system.debug('Quote '+quote.Id+' was added to reset quotes');
					resetQuotes.add(quote);
				}
				else{
					regularQuotes.add(quote);
				}
			}
		

			//If there are any quotes in the reset list
			//pass those to the deleteTiers() function 
			//Retrieve the list of all tiers related to any record still in the 'quotes' list
			//pass this list of tiers into the function too
			if(resetQuotes.size()>0){
				tiers = getTiers(quotes);
				deleteTiers(resetQuotes, tiers);
			}
			system.debug('Quotes have been reset - regularQuotes list size = '+regularQuotes.size());
			system.debug('Quotes have been reset - resetQuotes list size = '+resetQuotes.size());



			//If there are any quotes in the regular quote list, iterate through them all
			//Use a nested loop to find those which have tier records in the list of all related tiers.
			//Remove those quotes
			if(regularQuotes.size()>0){
				tiers = getTiers(quotes);
				system.debug('tiers list to check if quote already has tiers size = '+tiers.size());
				for(Pricing_tier__c tr : tiers){
					for (Integer i = (regularQuotes.size()-1) ; i>= 0 ; i--){
						if(tr.Quote__c == regularQuotes[i].Id){
							regularQuotes.remove(i);
						}
					}
				}
			}

			//Instantiate 2 lists - one for quotes with Activated tiers, one for those without
			Set<SBQQ__Quote__c> quotesWithActive = new Set<SBQQ__Quote__c>();
			Set<SBQQ__Quote__c> quotesNoActive = new Set<SBQQ__Quote__c>();

			//Instantiate a list for any active tiers found
			List<Pricing_tier__c> activeTiers = new List<Pricing_tier__c>();

			//If there are any quotes remaining
			//Query all Activated tiers which are related to the same Account as the remaining quotes
			if(regularQuotes.size()>0){

				//get  list of all the fields on the Pricing Tier object
				List<String> lstFieldNames = getLstFieldNames();
         
				// Use the List to select all fields from all Actiavated Master Pricing Tier records
				activeTiers = Database.query('SELECT ' + String.join(lstFieldNames, ',') + 
				' FROM Pricing_tier__c WHERE Activated__c = TRUE AND RecordType.DeveloperName ='+
				' \'Pricing_Tier\' AND Account__c IN :accountIDs');

				
				system.debug('After querying - activeTiers list size = '+activeTiers.size());
				

				//If there are any Activated tiers found
				//Iterate through all the remaining quotes using a nested loop to identify those which have 
				//Actiavted pricing tiers on their Account. Add these quotes to the list for quotes with Activated
				//tiers. Add those that don't to the separate list for those without.
				
				quotesNoActive.addAll(regularQuotes);
				system.debug('After adding all regularQuotes into quotesNoActive - quotesNoActive list size = '+quotesNoActive.size());

				if(activeTiers.size()>0){
					
					//Instantiate a map to hold the quotes with no activated tiers and their IDs
					Map<Id, SBQQ__Quote__c> quotesNoActiveMap = new Map<Id, SBQQ__Quote__c>();

					//Add these quotes and IDs to it
					for(SBQQ__Quote__c oh : quotesNoActive){
						quotesNoActiveMap.put(oh.Id, oh);
					}
					
					//If a quote is identified as having an activated tier, 
					//add it to the quotesWithActive list
					for(SBQQ__Quote__c quo : regularQuotes){
						for(Pricing_tier__c ti : activeTiers){
							if(quo.SBQQ__Account__c == ti.Account__c){
								quotesWithActive.add(quo);
								break;
							}
						}
					}

					//Loop back through the quotesNoActive list if any of the records in there
					// were added to the quotesWithActive list, remove their record from quotesNoActiveMap
					for (SBQQ__Quote__c quote : quotesNoActive){
						for(SBQQ__Quote__c quo : quotesWithActive){
							if(quo.Id == quote.Id){
								quotesNoActiveMap.remove(quo.Id);
							}
						}
					}

					//Empty the quotesNoActive list and just add in all the records 
					//left in quotesNoActiveMap
					quotesNoActive.clear();
					for(Id id : quotesNoActiveMap.keyset()){
						quotesNoActive.add(quotesNoActiveMap.get(id));
					}
					system.debug('After splitting quotes with and without active tiers - '+
					'quotesWithActive list size = '+quotesWithActive.size());
				}
			}
			//Instatiate a list for tiers that need to be updated and a list for their quotes
			List<Pricing_tier__c> tiersToUpdate = new List<Pricing_tier__c>();
			List<SBQQ__Quote__c> tiersToUpdateQuotes = new List<SBQQ__Quote__c>();

			//If the new list of quotes with Activated tiers on their Accounts contains records
			//pass it and the Actiavted tiers into the createFromActivatedTiers() function
			//Assign the list of tiers returned to the list of tiers that need to be updated
			if(quotesWithActive.size()>0){
				tiersToUpdate = createFromActivatedTiers(quotesWithActive, activeTiers);
				tiersToUpdateQuotes.addAll(quotesWithActive);
			}

			system.debug('No. of records in quotesNoActive = '+quotesNoActive.size());
			system.debug('No. of records in resetQuotes = '+resetQuotes.size());

			//Combine the list of quotes that don't have Activated tiers on their Account and the list of 
			//quotes which had their tiers deleted (Reset_tiers__c = TRUE)
			quotesNoActive.addAll(resetQuotes);
				

			//If the list contains records pass it into createFromMasterTiers() 
			//Add the list of tiers returned to the list of tiers that need to be updated
			if(quotesNoActive.size()>0){
				system.debug('quotesNoActive & resetQuotes are passed in to createFromMasterTiers');
				tiersToUpdate.addAll(createFromMasterTiers(quotesNoActive));
				tiersToUpdateQuotes.addAll(quotesNoActive);
			}

			//Pass the list of tiers that need to be updated into the assignTierRelationships() function
			if(tiersToUpdate.size()>0){
				insert tiersToUpdate;
				assignTierRelationships(tiersToUpdateQuotes, tiersToUpdate);
				update tiersToUpdate;
			}

		}
		//Lastly untick the Reset_tiers__c field on all reset quotes
		if(untickResetQuotes.size()>0){
			//Iterate through all records in the untick list and update Reset_tiers__c to FALSE
			for(SBQQ__Quote__c q : untickResetQuotes){
				q.Reset_tiers__c = FALSE;
			}
			//Perform update on records in the new list
			update untickResetQuotes;
		}
		
	}
	


//--------------------------------------------------------------------------------------------------------------

//--------------------------------------------------------------------------------------------------------------
	
	public void deleteTiers (list <SBQQ__Quote__c> quotes, list <Pricing_tier__c> tiers){

		//Instatiate a list of tiers to be deleted
		List<Pricing_tier__c> toBeDeleted = new List<Pricing_tier__c>();
		
		//Iterate all the tiers. Use a nested loop to check if any of them have a parent quote in quotes.
		//If they do, add them to the list to be deleted
		for(Pricing_tier__c tier : tiers){
			for(SBQQ__Quote__c quote : quotes){
				system.debug('Quote '+quote.Id+' has its tiers deleted');
				if(tier.Quote__c == quote.Id){
					system.debug('Tier '+tier.Name+' is deleted');
					toBeDeleted.add(tier);
				}
			}
		}
		
		//If there are any records in the list of tiers to be deleted, delete them
		if(toBeDeleted.size()>0){
			delete toBeDeleted;
		}

		
		//Instantiate a new list of quotes to have the Reset_Tiers__c value set back to FALSE
		//Retrieve all quotes passed into this function and assign them to this new list
		List<SBQQ__Quote__c> resetQuotes = [SELECT Id, Reset_tiers__c FROM SBQQ__Quote__c WHERE Id IN :quotes];
		untickResetQuotes.addAll(resetQuotes);
		
	}


//--------------------------------------------------------------------------------------------------------------

//--------------------------------------------------------------------------------------------------------------
	
	public list<Pricing_Tier__c> getTiers (list <SBQQ__Quote__c> quotes){
		
		//If the list is already populated, just return the list
		//Otherwise, query all tiers related to the quotes passed in
		//and return that list
		if(allTiers.size()>0){
			return allTiers;
		}
		else{

			lstFieldNames = getLstFieldNames();
         
			// Use the List to select all fields from all Actiavated Master Pricing Tier records
			List<Pricing_tier__c> allTiers = Database.query('SELECT ' + String.join(lstFieldNames, ',') + 
			' FROM Pricing_tier__c WHERE Quote__r.Id IN :quotes');
			
			
			return allTiers;
		}
	}

//--------------------------------------------------------------------------------------------------------------

//--------------------------------------------------------------------------------------------------------------
	
public List<String> getlstFieldNames (){
		
	//If the list is already populated, just return the list
	//Otherwise, query all tiers related to the quotes passed in
	//and return that list
	if(lstFieldNames.size()>0){
		return lstFieldNames;
	}
	else{
		// Get the Map of Schema of Pricing_Tier__c SObject so you can query all its fields
		Map<String, Schema.SObjectField> fieldMap = Pricing_Tier__c.sObjectType.getDescribe().fields.getMap();
          
		// Add the names of all the fields to a String list
		Set<String> setFieldNames = fieldMap.keySet();
		lstFieldNames = new List<String>(setFieldNames);
		return lstFieldNames;
	}

	
}



//-----------------------------------------------------------------------------------------------------------------------

//-------------------------------------------------------------------------------------------------------------------------
    
    public list <Pricing_tier__c> createFromMasterTiers (Set <SBQQ__Quote__c> quotes){

		//Get a list of all the names of the fields on the Pricing Tier object
		lstFieldNames = getLstFieldNames();
         
		// Use the List to select all fields from all Actiavated Master Pricing Tier records
		List<Pricing_tier__c> masterTiers = Database.query('SELECT ' + String.join(lstFieldNames, ',') + 
		' FROM Pricing_tier__c WHERE Activated__c = TRUE AND RecordType.DeveloperName = \'Master_Pricing_Tier\'');

		if(masterTiers.size()==0){

			CalloutException e = new CalloutException();
			e.setMessage('It would appear the neccesary master template tiers are not setup. '+
			'Please contact your Salesforce support team and share a screenshot of this error with them.');
			throw e;
		
		}
		else{
			//Retrieve the correct record type id to assign to new tiers
			Id recordTypeId = 
			Schema.SObjectType.Pricing_tier__c.getRecordTypeInfosByDeveloperName()
			.get('Pricing_Tier').getRecordTypeId();

			//Instantsiate list to hold new tier records to be created
			List<Pricing_tier__c> newTiers = new List<Pricing_tier__c>();

			//Iterate through quotes using a nested loop to work through each Master Pricing Tier
			//creating a Pricing Tier record for each
			for(SBQQ__Quote__c quote : quotes){
				for(Pricing_Tier__c master : masterTiers){
					if(quote.Pricing_Model__c == master.Master_Tier_Type__c
					&& quote.Contracting_Currency__c == String.valueOf(master.CurrencyISOCode).left(3)){
						Pricing_tier__c newTier = master.clone(FALSE,TRUE,FALSE,FALSE);
						newTier.recordTypeId = recordTypeId;
						newTier.Account__c = quote.SBQQ__Account__c;
						newTier.Opportunity__c = quote.SBQQ__Opportunity2__c;
						newTier.Master_Tier_Type__c = '';
						newTier.Quote__c = quote.Id;
						newTier.Next_tier__c = null;
						newTier.Previous_tier__c = null;
						newTier.Last_Tier__c = null;
						newTier.First_Tier__c = null;
						newTier.Activated__c = false;
						newTier.Default__c = true;
						newTier.Default_Management_Fee__c = master.Management_Fee__c;
						newTier.Default_Minimum_Fee__c = master.Minimum_Fee__c;
						newTIer.Default_Setup_Fee__c = master.Setup_Fee__c;

						//Add these new Pricing Tier records to the list of new tiers
						newTiers.add(newTier);
					}
				}
				
			}

			//return this list of new tiers
			system.debug('New tiers returned from createFromMasterTiers - newTiers list size = '
			+newTiers.size());
			return newTiers;
		}
    }
    

//---------------------------------------------------------------------------------------------------
 
//----------------------------------------------------------------------------------------------------
    
    public list <Pricing_tier__c> createFromActivatedTiers (Set <SBQQ__Quote__c> quotes, list <Pricing_Tier__c> activeTiers){
    	
		//Instantiate a list to hold all new tiers being created
		List<Pricing_tier__c> newTiers = new List<Pricing_tier__c>();

		

		//Iterate through quotes
		system.debug('Number of quotes passed into createFromActivatedTiers = '+quotes.size());
		system.debug('Number of active tiers passed into createFromActivatedTiers = '+activeTiers.size());
		for(SBQQ__Quote__c quote : quotes){

			//Use a nested loop to sift through the activated tiers
			//Clone each activated tier
			//Unmark the new clone as Activated, link it to the current quote and its Opportunity etc
			for(Pricing_Tier__c aTier : activeTiers){
				if(aTier.Account__c == quote.SBQQ__Account__c){
					system.debug('Old active tier - Mgmt Fee:'+aTier.Management_Fee__c);
					Pricing_Tier__c newTier = aTier.clone(FALSE,TRUE,FALSE,FALSE);
					newTier.Activated__c = FALSE;
					newTier.Quote__c = quote.Id;
					newTier.Opportunity__c = quote.SBQQ__Opportunity2__c;
					//newTier.Default__c = true;
					system.debug('New tier from active tiers - Mgmt Fee:'+newTier.Management_Fee__c);
					//Add the cloned tier to the list of new tiers
					newTiers.add(newTier);
				}
			}
			

		}
		system.debug('No. of tiers created from active tiers = '+newTiers.size());
		//return the list of new tiers
		return newTiers;
        
	}

//---------------------------------------------------------------------------------------------------
 
//---------------------------------------------------------------------------------------------------
    
	public list <Pricing_tier__c> assignTierRelationships (List<SBQQ__Quote__c> quotes, list <Pricing_tier__c> tiers){
    	
		//Instantiate a list for quote specific tiers
		List<Pricing_tier__c> thisQuotesTiers = new List<Pricing_tier__c>();

		//Iterate through the list of quotes
		//Remove all tiers from the list of quote specific tiers#
		for(SBQQ__Quote__c quote : quotes){
			thisQuotesTiers.clear();
			system.debug('After clearing quote specific tiers list = '+thisQuotesTiers.size());

			//Use a nested loop to subsequently work through each tier in the list passed in
			for(Pricing_Tier__c tier : tiers){
				//Identify any tier that belongs to the current quote and add them 
				//to the list of quote specific tiers instantiated above
				if(tier.Quote__c == quote.Id){
					thisQuotesTiers.add(tier);
				}
			}
			//Once you have iterated through all tiers for this quote - 
			//Make sure the list of quote specific tiers is ordered based on each tier's Tier_number__c
			system.debug('When calling orderTiers there are '+thisQuotesTiers.size()+' many tiers.');
			thisQuotesTiers = orderTiers(thisQuotesTiers);

			//Once tiers are ordered, split them into those which are default and those which are not
			//List<Pricing_Tier__c> defaultTiers = new List<Pricing_Tier__c>();
			//List<Pricing_Tier__c> addedTiers = new List<Pricing_Tier__c>();

			//for(Pricing_Tier__c t : thisQuotesTiers){
				//if(t.Default__c == TRUE){
					//defaultTiers.add(t);
				//}
				//else{
					//addedTiers.add(t);
				//}
			//}
			//Splitting the tiers into default and added (as done above) is no longer neccessary 
			//for expected behavior. I have commented out the above and used the thisQuotesTiers list
			//below so that all tiers are handled as the default tiers were being handled.

			// Iterate through this list of quote specific tiers
			for(Integer x = 0;x<thisQuotesTiers.size();x++ ){

				//Update the 'First_Tier__c' field value to the Id of the first tier in the list
				//Update the 'Previous_tier__c' field value to the Id of the previous tier in the list
				//Do this on all tiers in the list except the first
				if(x!=0){
					thisQuotesTiers[x].First_Tier__c = thisQuotesTiers[0].Id;
					thisQuotesTiers[x].Previous_tier__c = thisQuotesTiers[x-1].Id;
				}

				//Updat the 'Last_Tier__c' field value to the Id of the last tier in the list
				//Update the 'Next_tier__c' field value to the Id of the next tier in the list
				//Do this on all tiers in the list excpet the last
				if(x!=thisQuotesTiers.size()-1){
					thisQuotesTiers[x].Last_Tier__c = thisQuotesTiers[thisQuotesTiers.size()-1].Id;
					thisQuotesTiers[x].Next_tier__c = thisQuotesTiers[x+1].Id;
				}
			}

			//The below code was being used to handle the added tiers differently to the default tiers
			//but as mentioned above this is no longer necessary 
			
			// Iterate through this list of quote specific added/non-default tiers
			//for(Integer x = 0;x<addedTiers.size();x++){

				//This seems to only account for extra tiers added on to default tiers on a Quote

				
				//if((x == 0) && defaultTiers[defaultTiers.size()-1] != null){
					//addedTiers[x].Previous_tier__c = defaultTiers[defaultTiers.size()-1].Id;
				//}
				

				//Otherwise it should be the previous tier in this list
				//else{
					//addedTiers[x].Previous_tier__c = addedTiers[x-1].Id;
					//if(x != addedTiers.size()-1){
						//addedTiers[x].Next_tier__c = addedTiers[x+1];
					//}
				//}
			//}
		}

		//Return the same list of tiers as was passed in (now that they have been updated)
		return tiers;
	}

//---------------------------------------------------------------------------------------------------
 
//----------------------------------------------------------------------------------------------------
    
	public list <Pricing_tier__c> orderTiers (list <Pricing_tier__c> tiers){
    	
		//Instantiate a list of tiers ordered based on Tier_number__c
        List <Pricing_tier__c> orderedTiers = new List <Pricing_tier__c>();

		//Instantiate a counter set to 1 
		Integer y = 1;

		system.debug('When ordering tiers - tiers list size = '+tiers.size());

		//Loop through all the tiers passed in, adding the tier which has a Tier_number__c matching y to
		//the orderedTiers list
		for(Integer x = 0; y<=tiers.size();x++){
			system.debug('Tier_number__c = '+tiers[x].Tier_number__c + ' AND y = '+y);
			if(tiers[x].Tier_number__c == y){
				orderedTiers.add(tiers[x]);
				//once you've matched the tier for this value of y, go back to the start of the tier list
				x=-1;
				//and move to the next Tier_number__c/y value and look for it in the next loop
				y++;
			}
		}

		return orderedTiers;
	}

}