global class SurveyRelationshipBatchable implements Database.Batchable<sObject> {
    
    private String query;
    
    global SurveyRelationshipBatchable(String soql){
        query = soql;
    }
    
    
    global Database.Querylocator start(Database.BatchableContext bc){
        return Database.getQuerylocator(query);
    } 
    
    // The batch job executes and operates on one batch of records
    global void execute(Database.BatchableContext bc, List<Contact> scope){
        Invocable.Action sendInvitation = Invocable.Action.createCustomAction('flow','Relationship_Survey_Email_Alert');

        for(Contact contactRecipient: scope){
            sendInvitation.addInvocation(); // build interview for each record
            sendInvitation.setInvocationParameter('var_ContactRecipient', String.valueOf(contactRecipient.id));
        }
        sendInvitation.invoke();
    }
    
    // The batch job finishes
    global void finish(Database.BatchableContext bc){
        //finish
    }
}