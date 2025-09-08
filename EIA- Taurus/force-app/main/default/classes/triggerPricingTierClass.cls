/* 

Written by Tony Clinton

tested in testTriggerCPQQuoteClass


*/
  
public class triggerPricingTierClass implements objectTriggerHandler.ITriggerEntry
{	
	 
	

/*---------------------------------------------------------------------------------------------------
    Main Entry 
----------------------------------------------------------------------------------------------------*/	
    
    
	public void MainEntry (String TriggerObject, Boolean isBefore, Boolean isDelete, Boolean isAfter
	   , Boolean isInsert, Boolean isUpdate, Boolean isExecuting,
	    List<SObject> newList, Map<Id, SObject> newMap, List<SObject> oldList, Map<Id, SObject> oldMap){

		if(isInsert  && isBefore){
			insertEntryRequirement(newList);
		}
        if(isUpdate  && isBefore){
			updateEntryRequirement(newList, oldList);
		}
        if(isDelete  && isBefore){
			rollBackPrevious(oldList);
            //untickDefaultOnRemaining(oldList);

		}
        if(isUpdate  && isAfter){
			applyCalcPrices(newList, oldList);
		}
		
    }
/*--------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------*/
	
	public void insertEntryRequirement (list <Pricing_Tier__c> newList){

        //Pass the tiers which are not Default__c and have a value in Previous_tier__c
        //into the function that performs updates.
		List<Pricing_Tier__c> upPreviousTiers = new List <Pricing_Tier__c>();
        

        for(Pricing_Tier__c pt : newList){
            system.debug('Tier id = '+pt.Previous_tier__c+' / '+pt.Previous_tier__r.Id);
            if(pt.Default__c == FALSE && pt.Previous_tier__c != null){
                upPreviousTiers.add(pt);
            }
            
        }

        if(upPreviousTiers.size()>0){
            system.debug('Tiers are passed to update previoius tier function');
            updatePrevious(upPreviousTiers);
        }

        

	}

/*--------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------*/
	
    public void updateEntryRequirement (list <Pricing_Tier__c> newList, list <Pricing_Tier__c> oldList){

        //Pass the tiers which are not Default__c, have a value in Previous_tier__c
        // and have had their Lower Bound updated into the function that performs updates.
        
        List<Pricing_Tier__c> upPreviousTiers = new List <Pricing_Tier__c>();
        
    
        for(Integer x=0;x<newList.size();x++){
            system.debug('Tier id = '+newList[x].Previous_tier__c+' / '+newList[x].Previous_tier__r.Id);
            if(newList[x].Default__c == FALSE && newList[x].Previous_tier__c != null 
            & newList[x].Lower_Bound__c != oldList[x].Lower_Bound__c){
            upPreviousTiers.add(newList[x]);
            }
            
        }

        if(upPreviousTiers.size()>0){
            system.debug('Tier are passed to update previoius tier function');
            updatePrevious(upPreviousTiers);
        }
        /*if(calcTiersIDs.size()>0){
            system.debug('IDs are passed to update apply calculated prices function');
            applyCalcPrices(calcTiersIDs,quoteIDs);
        }*/

    }



/*--------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------*/
	
    public void  updatePrevious(list <Pricing_Tier__c> ptList){

        //Get a set of all the IDs of previous tiers
        Set<Id> previousIDs = new Set<Id>();

        for(Pricing_Tier__c pt : ptList){
            previousIDs.add(pt.Previous_tier__c);
        }

        //Use the list of previous tiers to query those records
        List<Pricing_Tier__c> previousPTs = [SELECT Next_tier__c, Upper_Bound__c FROM Pricing_Tier__c
        WHERE Id IN :previousIDs];

        //Assign the previous tiers the Next_tier__c and Lower_Bound__c values from 
        //the new tiers
        if(previousPTs.size()>0){
            system.debug('Previous Tier are found in update function');
            for(Pricing_Tier__c prevPT : previousPTs){
                for(Pricing_Tier__c pt : ptList){
                    if(pt.Previous_tier__c == prevPT.Id){
                        prevPT.Upper_Bound__c = pt.Lower_Bound__c;
                        prevPT.Next_tier__c = pt.id;
                        //Assigning the Id here does not work as this is in Before context.
                        //Oddly in the debug statement below pt.Next_tier__c renders with an Id
                        //But this Id cannot be used/assigned until record is written to the database.
                        //Instead the Next_tier__c value is assigned via Flow in after context:
                        //Pricing_Tier_Flow

                        system.debug('Upper_Bound__c = '+pt.Lower_Bound__c+' + Next_tier__c = '+pt.Id
                        + ' String value of Id = '+String.valueOf(pt) );
                        
                    }
                }
            }
            //Commit the changes in an update
            system.debug('Previous Tiers updated.');
            update previousPTs;
        }
        
        
    }
/*--------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------*/
	
/*public void untickDefaultOnRemaining (list <Pricing_Tier__c> oldList){

    system.debug('Tier deleted - untickDefaultOnRemaining');
    
    //Instantiate some lists/sets to hold the records to be updated and their relevant IDs/related IDs
    List<Pricing_Tier__c> remainingTiers = new List <Pricing_Tier__c>();
    Set<Id> tierQuoteIDs = new Set<Id>();
    Set<Id> tierIDs = new Set<Id>();

    //Instantiate a list of tiers to eventually be updated
    List<Pricing_Tier__c> tiersToUpdate = new List<Pricing_tier__c>();

    //Select the tiers which are Default__c, have a value in Previous_tier__c
    // and have been deleted. Capture some of their details in lists to be used to query related tiers
    for(Integer x=0;x<oldList.size();x++){
        if(oldList[x].Default__c == TRUE && oldList[x].Previous_tier__c != null){
            tierQuoteIDs.add(oldList[x].Quote__c);
            tierIDs.add(oldList[x].Id);
        }
    }
    //If there are quotes that need to have their tiers unticked as Default
    if(tierQuoteIDs.size()>0){
        system.debug('The default tiers on the same quote as the deleted tiers are found using DML');
        List<Pricing_Tier__c> otherTiers = [SELECT Default__c, Quote__c FROM Pricing_Tier__c WHERE
        Quote__c IN :tierQuoteIDs AND Id NOT IN :tierIDs];

        if(otherTiers.size()>0){
            for(Pricing_Tier__c otherT : otherTiers){
                otherT.Default__c = FALSE;
                tiersToUpdate.add(otherT);
            }
        }
    }
    if(tiersToUpdate.size()>0){
        update tiersToUpdate;
    }
}*/
/*--------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------*/
	
    public void rollBackPrevious (list <Pricing_Tier__c> oldList){
        //Adjust values on the tier prior to the one being deleted and u

        system.debug('Tier deleted - rollBackPrevious');
        
        //Instantiate some lists/sets to hold the records to be updated and their relevant IDs/related IDs
        List<Pricing_Tier__c> deletedTiers = new List <Pricing_Tier__c>();
        Set<Id> tierQuoteIDs = new Set<Id>();
        Set<Id> tierIDs = new Set<Id>();
        Set<Id> deletedDefultQIDs = new Set<Id>();

        //Instantiate a list of tiers to eventually be updated
        List<Pricing_Tier__c> tiersToUpdate = new List<Pricing_tier__c>();
   
        //Select the tiers which are not Default__c, have a value in Previous_tier__c
        // and have been deleted. Capture some of their details in lists to be used to query related tiers
        for(Integer x=0;x<oldList.size();x++){
            if(/*oldList[x].Default__c == FALSE &&*/ oldList[x].Previous_tier__c != null){
                deletedTiers.add(oldList[x]);
                tierQuoteIDs.add(oldList[x].Quote__c);
                tierIDs.add(oldList[x].Id);
                /*if(oldList[x].Default__c == TRUE){
                    deletedDefultQIDs.add(oldList[x].oldList[x].Quote__c);
                }*/
            }
            /*I was going to build in logic to prevent the deletion of default tiers but I think this
            can be best accomplished by removing the Pricing Tier related list from the page layout
            and forcing interactions with tiers via the visual component

            ACTUALLY, now that requirements have changed, users need to be able to delete Default tiers 
            too. Now when a Default tier is deleted, all Default tiers should be downgraded to non-Default
            so that no cascading updates continue to take place.

            else if(oldList[x].Default__c == TRUE && && oldList[x].Previous_tier__c != null){
                upPreviousTiers.add(oldList[x]);
                tierQuoteIDs.add(oldList[x].Quote__c);
                tierIDs.add(oldList[x].Id);
                
            }*/
        }
        
        //If tier records in need of update have been idendified
        if(deletedTiers.size()>0){
            system.debug('The tiers on the same quote as the deleted tiers are checked');
            List<Pricing_Tier__c> otherTiers = [SELECT Tier_number__c, Quote__c FROM Pricing_Tier__c WHERE
            Quote__c IN :tierQuoteIDs AND Id NOT IN :tierIDs];

        
            for(Pricing_Tier__c pt : deletedTiers){
                for(Pricing_Tier__c otherT : otherTiers){
                    if(pt.Quote__c == otherT.Quote__c && otherT.Tier_number__c >= pt.Tier_number__c){
                        system.debug('ERROR: otherT.Tier_number__c = '+otherT.Tier_number__c+
                        '  pt.Tier_number__c = '+pt.Tier_number__c);
                        
                        CalloutException e = new CalloutException();
                        e.setMessage('You cannot delete this Pricing Tier record until all tiers '+
                        'that follow it are first deleted. Start by deleting the last tier in the sequence.');
                        throw e;
                    }
                    if(pt.Quote__c == otherT.Quote__c && otherT.Id == pt.Previous_tier__c){
                        system.debug(' otherT.Id = '+otherT.Id+'  pt.Previous_tier__c = '+pt.Previous_tier__c);
                        otherT.Upper_Bound__c = null;
                        otherT.Next_tier__c = null;
                        system.debug('Upper_Bound__c = null '+'  Next_tier__c = null');
                        if(tiersToUpdate.contains(otherT)==FALSE){
                            tiersToUpdate.add(otherT);
                        }
                    }
                    //If the tier being deleted is a Default tier, untick all other tiers on the
                    //same Quote that are Default
                    if(pt.Quote__c == otherT.Quote__c && pt.Default__c == TRUE){
                        otherT.Default__c = FALSE;
                        if(tiersToUpdate.contains(otherT)==FALSE){
                            tiersToUpdate.add(otherT);
                        }
                    }
                }
                /*if(deletedDefultQIDs.contains()){
                    otherT.Default__c = FALSE;
                    tiersToUpdate.add(otherT);
                }*/
            }
        }
        if(tiersToUpdate.size()>0){
            update tiersToUpdate;
        }
    }


    /*--------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------*/
	
    public void applyCalcPrices (List <Pricing_Tier__c> newList, List <Pricing_Tier__c> oldList){

        system.debug(' - applyCalcPrices');

        List<Pricing_tier__c> listToUpdate = new List<Pricing_tier__c>();

        for(Integer x=0;x<newList.size();x++){
            if(newlist[x].Previous_tier__c == oldList[x].Previous_tier__c &&
            newlist[x].Last_Tier__c == oldList[x].Last_Tier__c &&
            newlist[x].First_Tier__c == oldList[x].First_Tier__c &&
            newlist[x].Next_tier__c == oldList[x].Next_tier__c){
                listToUpdate.add(newlist[x]);
            }
        }

        if(listToUpdate.size()>0){

            //Collect the IDs of the updated default first/last tiers and their quotes
            Set<Id> quoteIDs = new Set <Id>();
            Set<Id> calcTiersIDs = new Set <Id>();

            for(Integer x=0;x<listToUpdate.size();x++){
                if(listToUpdate[x].Default__c == TRUE && listToUpdate[x].Activated__c == FALSE &&
                    (listToUpdate[x].First__c == TRUE || listToUpdate[x].Last__c == TRUE)){
                        system.debug('Tier '+listToUpdate[x].Name+' was added to applyCalcPricesList');
                        quoteIDs.add(listToUpdate[x].Quote__c);
                        calcTiersIDs.add(listToUpdate[x].Id);
                }
            }

            //if such IDs have been found and collected into sets
            if(calcTiersIDs.size()>0){

                // Get the Map of Schema of Pricing_Tier__c SObject so you can query all its fields
		        Map<String, Schema.SObjectField> fieldMap = Pricing_Tier__c.sObjectType.getDescribe().fields.getMap();
          
		        // Add the names of all the fields to a String list
		        Set<String> setFieldNames = fieldMap.keySet();
		        List<String> lstFieldNames = new List<String>(setFieldNames);

         
		        // Use the List to select all fields from all the non First/Last default tiers on the same quotes
		        List<Pricing_tier__c> tiers = Database.query('SELECT ' + String.join(lstFieldNames, ',') + 
		        ' FROM Pricing_tier__c WHERE Quote__c IN :quoteIDs AND Id NOT IN :calcTiersIDs '+
                'AND Default__c = TRUE AND First__c = FALSE AND Last__c = FALSE');

                //Create parameter
                Map<String, Object> Params = new Map<String, Object>();
                Params.put('tiersToUpdate', tiers);

                //create instance of Interview, passing the queried tiers in a parameter
                Flow.Interview.Apply_Calculated_Prices_to_Tiers calcFlow = 
                new Flow.Interview.Apply_Calculated_Prices_to_Tiers(Params);

                system.debug('Flow is invoked');
                //Invoke start method
                calcFlow.start();
                system.debug('Flow is done');
            }
        }
        
    }



}