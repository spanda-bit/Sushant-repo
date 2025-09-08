@isTest(IsParallel=false)
public class SureyRelationshipSchedulableTest {
	@testSetup
    static void testSetupData() {
        SurveyRelationshipSchedulable schedulableSurvey = new SurveyRelationshipSchedulable();
        List<Contact> contactInsert = new List<Contact>();
        for (Integer i = 0; i < 200; i++) {
            contactInsert.add(new Contact(
            Email = 'testemail'+ i +'@test.com',
            FirstName = 'testfirst' + i,
            LastName = 'testLast' + i,
            Send_Relationship_Survey__c = true));
        }
        
        Test.startTest();
        	insert contactInsert;
        Test.stopTest();
    }
    @istest 
    static void testSurveyRelationshipSchedulable() {
        SurveyRelationshipSchedulable schedulableSurvey = new SurveyRelationshipSchedulable();
        String jobId = System.schedule('Test Job', '0 0 23 * * ?', schedulableSurvey);
        
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime
                          FROM CronTrigger WHERE Id = :jobId];
    }
    @istest 
    static void testSurveyRelationshipBatchable() {
        
        Test.startTest();
        	Database.executeBatch(new SurveyRelationshipBatchable('SELECT Id, Email, FirstName, LastName, Relationship_Survey_Analysis__c FROM Contact WHERE Send_Relationship_Survey__c = true LIMIT 3750'));
        Test.stopTest();
    }
    
}