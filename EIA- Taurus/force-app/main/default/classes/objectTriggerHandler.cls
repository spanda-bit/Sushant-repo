/*Written by Tony CLinton Jan 2019

Standard trigger dispatcher/handler
*/
public class objectTriggerHandler {
	
    public static Boolean InTrigger = false;
    
    public interface ITriggerEntry 
    {
        void MainEntry (String TriggerObject, Boolean isBefore, Boolean isDelete, Boolean isAfter, Boolean isInsert, Boolean isUpdate, Boolean isExecuting,
            List<SObject> newList, Map<Id, SObject> newMap, List<SObject> oldList, Map<Id, SObject> oldMap);
    }
    
    public static ITriggerEntry activeFunction = null;

/*---------------------------------------------------------------------------------------------------
    Main Entry
----------------------------------------------------------------------------------------------------*/
    
    public static void MainEntry (String TriggerObject, Boolean isBefore, Boolean isDelete, Boolean isAfter, Boolean isInsert, Boolean isUpdate, Boolean isExecuting,
        List<SObject> newList, Map<Id, SObject> newMap, List<SObject> oldList, Map<Id, SObject> oldMap)
    {
       
         
		/*
        if (TriggerObject == 'CPQ Quote')
        {
            
            InTrigger = true;
            activeFunction = new triggerCPQQuoteClass();
            activeFunction.MainEntry (TriggerObject, isBefore, isDelete, isAfter, isInsert, isUpdate, isExecuting, newList, newMap, oldList, oldMap);
            InTrigger = false;
        }*/

        if (TriggerObject == 'Pricing Tier')
        {
            
            InTrigger = true;
            activeFunction = new triggerPricingTierClass();
            activeFunction.MainEntry (TriggerObject, isBefore, isDelete, isAfter, isInsert, isUpdate, isExecuting, newList, newMap, oldList, oldMap);
            InTrigger = false;
        }
       
        
        
    }

// End of Apex
    
}