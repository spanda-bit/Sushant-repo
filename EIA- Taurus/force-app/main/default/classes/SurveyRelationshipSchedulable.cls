global class SurveyRelationshipSchedulable implements Schedulable {
    global void execute(SchedulableContext ctx) {
        String soql = 'SELECT Id, Email, FirstName, LastName, Relationship_Survey_Analysis__c FROM Contact WHERE Send_Relationship_Survey__c = true AND RecordType.DeveloperName != \'Professional\' LIMIT 3750';
        SurveyRelationshipBatchable batch = new SurveyRelationshipBatchable(soql);
        Database.executebatch(batch, 150);
    }
}