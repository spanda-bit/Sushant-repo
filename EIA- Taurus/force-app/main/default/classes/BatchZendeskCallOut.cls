/*******************************************************************************************
* @Name         BatchZendeskCallOut 
* @Author       Yuvraj 
* @Date         05/09/2023
* @Description  This class call ZendeskCallOut class in the execute method.
*********************************************************************************************/
global class BatchZendeskCallOut implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {
    
    global String endPointUrl; 
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT EndPoint_Url__c,Authorization_Token__c,Max_Count__c FROM Zendesk_Configuration__c');
    }
    
    global void execute(Database.BatchableContext BC,List<Zendesk_Configuration__c> records){
        if(String.isEmpty(endPointUrl)){       
            endPointUrl = records[0].EndPoint_Url__c;
        }
        endPointUrl = ZendeskCallOut.doCallOut(endPointUrl, records[0].Authorization_Token__c, Integer.valueof(records[0].Max_Count__c));
    }
    
    global void finish(Database.BatchableContext BC){    
        
        try {
            if (String.isNotEmpty(endPointUrl)) {
                BatchZendeskCallOut zendeskCallOutObj = new BatchZendeskCallOut();
                zendeskCallOutObj.endPointUrl = endPointUrl;
                
                Database.executeBatch(zendeskCallOutObj);
            } else {
                System.debug('ZendeskCallOut batch end successfully');
            }
        } catch (Exception e) {
            System.debug('Error in finish method: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            
            // Throw an exception to break the execution
            throw new AuraHandledException('Batch execution failed: ' + e.getMessage());
        }
    }
}