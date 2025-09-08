@istest(IsParallel=true)
public class NPSCSATController_Test {
     @testSetup static void setup() {
         Country__c country = TestDataFactory.createCountryByCurrencyIsoCode('Belgium', 'EUR');
        List<Account> testAccts = new List<Account>();
        for(Integer i=0;i<2;i++) {
            testAccts.add(new Account(Name = 'TestAcct'+i,BillingCountry='Belgium'));
        }
        insert testAccts;
        recordtype rt = [select id,DeveloperName from RecordType where SobjectType ='Survey_Response__c' and DeveloperName='Customer_Onboarding'];
        List<Survey_Response__c> testSurvey = new List<Survey_Response__c>();  
         for(Integer i=0;i<10;i++) {
            testSurvey.add(new Survey_Response__c(Account__c=testAccts[0].Id,NPS__c=10,RecordTypeId=rt.Id,OSAT__c=4));
             
        }
         insert testSurvey;
     }
    
    @isTest static void testMethod1() {
        Account acct = [SELECT Id,Total_NPS_Calculation__c,All_Time_CSAT_Percent__c FROM Account WHERE Name='TestAcct0' LIMIT 1];
        Decimal NPS = NPSCSATController.getNPSRecord(acct.Id);
        Decimal CSAT = NPSCSATController.getCSATRecord(acct.Id);
        system.assertequals(NPS,100);
        system.assertequals(CSAT,100.00);

    }
}